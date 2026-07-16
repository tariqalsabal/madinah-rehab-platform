-- =============================================================================
--  32_mail_job_fix.sql : إعادة بناء مهمّة الإرسال بصلابة + استئناف فوري
--  -----------------------------------------------------------------------------
--  شغّله إذا أظهر التشخيص (31) أن المهمّة: غير موجودة / DISABLED / BROKEN /
--  next_run_date ماضٍ أو NULL. يجعل المهمّة:
--    • لا تتعطّل تلقائياً مهما تكرّر الفشل (max_failures كبير).
--    • تستأنف تلقائياً بعد أي إيقاف/إعادة تشغيل للقاعدة (الجدولة الدورية تكفي).
--    • تُعاد المحاولة عند فشل تشغيلة (restartable).
--  ثم يُفرّغ الطابور فوراً دون انتظار الدقيقة.
-- =============================================================================

BEGIN
  -- 1) أعد التجميع احترازياً (إن أصبح أي إجراء INVALID بعد التوقّف)
  BEGIN EXECUTE IMMEDIATE 'ALTER PROCEDURE RE_SEND_SMTP COMPILE';     EXCEPTION WHEN OTHERS THEN NULL; END;
  BEGIN EXECUTE IMMEDIATE 'ALTER PROCEDURE RE_MAIL_DISPATCH COMPILE'; EXCEPTION WHEN OTHERS THEN NULL; END;
  BEGIN EXECUTE IMMEDIATE 'ALTER PACKAGE RE_MAIL_PKG COMPILE BODY';   EXCEPTION WHEN OTHERS THEN NULL; END;

  -- 2) أسقط أي نسخة قديمة من المهمّة
  BEGIN DBMS_SCHEDULER.DROP_JOB('RE_MAIL_DISPATCH_JOB', force => TRUE); EXCEPTION WHEN OTHERS THEN NULL; END;

  -- 3) أنشئها من جديد (معطّلة مؤقتاً لضبط الخصائص قبل التشغيل)
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'RE_MAIL_DISPATCH_JOB',
    job_type        => 'PLSQL_BLOCK',
    job_action      => 'BEGIN RE_MAIL_DISPATCH; END;',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=MINUTELY;INTERVAL=1',
    enabled         => FALSE);

  -- 4) صلابة: لا تعطيل تلقائي، إعادة محاولة، أولوية، استمرار
  BEGIN DBMS_SCHEDULER.SET_ATTRIBUTE('RE_MAIL_DISPATCH_JOB','max_failures', 1000000); EXCEPTION WHEN OTHERS THEN NULL; END;
  BEGIN DBMS_SCHEDULER.SET_ATTRIBUTE('RE_MAIL_DISPATCH_JOB','restartable', TRUE);      EXCEPTION WHEN OTHERS THEN NULL; END;
  BEGIN DBMS_SCHEDULER.SET_ATTRIBUTE('RE_MAIL_DISPATCH_JOB','restart_on_failure', TRUE); EXCEPTION WHEN OTHERS THEN NULL; END;
  -- لا تتوقّف لو انتهت نافذة الموارد
  BEGIN DBMS_SCHEDULER.SET_ATTRIBUTE('RE_MAIL_DISPATCH_JOB','stop_on_window_close', FALSE); EXCEPTION WHEN OTHERS THEN NULL; END;

  -- 5) فعّلها
  DBMS_SCHEDULER.ENABLE('RE_MAIL_DISPATCH_JOB');

  -- 6) أعد جدولة الرسائل الفاشلة (إن وُجدت) لتُلتقَط من جديد
  UPDATE RE_MAIL_OUTBOX SET status='PENDING', attempts=0, last_error=NULL WHERE status='FAILED';

  -- 7) أفرغ الطابور فوراً (لا تنتظر الدقيقة)
  RE_MAIL_DISPATCH;
  COMMIT;
END;
/

-- تأكيد بعد الإصلاح: يجب enabled=TRUE و state=SCHEDULED و next_run خلال دقيقة
SELECT job_name, enabled, state, run_count, failure_count,
       TO_CHAR(last_start_date,'YYYY-MM-DD HH24:MI:SS') AS last_run,
       TO_CHAR(next_run_date ,'YYYY-MM-DD HH24:MI:SS') AS next_run
  FROM user_scheduler_jobs WHERE job_name = 'RE_MAIL_DISPATCH_JOB';

PROMPT >> 32_mail_job_fix.sql  أُعيد بناء المهمّة بصلابة + أُفرغ الطابور.
