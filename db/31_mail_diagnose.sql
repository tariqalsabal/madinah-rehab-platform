-- =============================================================================
--  31_mail_diagnose.sql : استكشاف سبب توقّف الإرسال التلقائي (المهمّة المجدوَلة)
--  -----------------------------------------------------------------------------
--  الحقيقة: مهمّة DBMS_SCHEDULER تعمل داخل الخادم 24/7 ولا تحتاج جلسة/متصفّح مفتوحاً.
--  إن توقفت فالسبب أحد: (أ) القاعدة أُوقفت، (ب) المهمّة تعطّلت/عُطّلت، (ج) إجراء INVALID.
--  نفّذ كل استعلام على حدة وأرسل النتائج. كل قسم يشرح ماذا يعني الناتج.
-- =============================================================================

-- ─────────────────────────────────────────────────────────────────────────────
-- (0) وقت القاعدة الآن — يؤكّد أنها تعمل، ويبيّن المنطقة الزمنية
--     إن اختلف الوقت كثيراً عن المتوقّع فقد أُعيد تشغيل القاعدة.
SELECT SYSTIMESTAMP AS db_now, DBTIMEZONE AS db_tz FROM dual;

-- ─────────────────────────────────────────────────────────────────────────────
-- (1) ❗الأهم: حالة المهمّة. ابحث عن:
--     ENABLED = TRUE  ؟   (إن FALSE → عُطّلت، الحل: DBMS_SCHEDULER.ENABLE)
--     STATE   = SCHEDULED ؟ (إن BROKEN/DISABLED → فشل متكرّر)
--     NEXT_RUN_DATE في المستقبل القريب (خلال دقيقة) ؟ (إن NULL/ماضٍ → لا تُجدوَل)
--     FAILURE_COUNT مرتفع ؟ (يدلّ على فشل متكرّر — انظر القسم 2 للسبب)
SELECT job_name, enabled, state, run_count, failure_count, restartable,
       TO_CHAR(last_start_date,'YYYY-MM-DD HH24:MI:SS') AS last_run,
       TO_CHAR(next_run_date ,'YYYY-MM-DD HH24:MI:SS') AS next_run,
       repeat_interval
  FROM user_scheduler_jobs
 WHERE job_name = 'RE_MAIL_DISPATCH_JOB';

-- إن لم يُرجع صفاً إطلاقاً → المهمّة غير موجودة أصلاً (لم تُنشأ أو حُذفت) → أعد تشغيل db/28.

-- ─────────────────────────────────────────────────────────────────────────────
-- (2) ❗الأهم: تاريخ التشغيلات الفعلية وأخطاؤها — يكشف "لماذا" توقّفت.
--     STATUS=SUCCEEDED يعني المهمّة عملت. FAILED + ERROR# + ADDITIONAL_INFO = السبب.
--     لاحظ آخر ACTUAL_START_DATE: إن كان قبل ساعات وتوقّف → هنا نقطة التوقّف.
SELECT TO_CHAR(actual_start_date,'YYYY-MM-DD HH24:MI:SS') AS run_t,
       status, error#, run_duration,
       SUBSTR(additional_info,1,200) AS info
  FROM user_scheduler_job_run_details
 WHERE job_name = 'RE_MAIL_DISPATCH_JOB'
 ORDER BY actual_start_date DESC
 FETCH FIRST 25 ROWS ONLY;

-- ─────────────────────────────────────────────────────────────────────────────
-- (3) سجلّ المهمّة (نظرة أوسع: متى عملت ومتى توقّفت)
SELECT TO_CHAR(log_date,'YYYY-MM-DD HH24:MI:SS') AS log_t, status, operation
  FROM user_scheduler_job_log
 WHERE job_name = 'RE_MAIL_DISPATCH_JOB'
 ORDER BY log_date DESC
 FETCH FIRST 25 ROWS ONLY;

-- ─────────────────────────────────────────────────────────────────────────────
-- (4) خصائص المهمّة الكاملة (max_failures, auto_drop, ...) — لتشخيص التعطّل التلقائي
SELECT attribute_name, value
  FROM user_scheduler_job_attributes
 WHERE job_name = 'RE_MAIL_DISPATCH_JOB'
   AND attribute_name IN ('MAX_FAILURES','MAX_RUNS','AUTO_DROP','RESTARTABLE',
                          'RESTART_ON_FAILURE','JOB_PRIORITY','STOP_ON_WINDOW_CLOSE')
 ORDER BY attribute_name;

-- ─────────────────────────────────────────────────────────────────────────────
-- (5) تراكم الطابور — كم رسالة معلّقة لم تُرسَل (دليل أن المهمّة متوقّفة)
SELECT status, COUNT(*) AS cnt,
       TO_CHAR(MIN(created_at),'YYYY-MM-DD HH24:MI') AS oldest,
       TO_CHAR(MAX(created_at),'YYYY-MM-DD HH24:MI') AS newest
  FROM RE_MAIL_OUTBOX
 GROUP BY status ORDER BY status;

-- ─────────────────────────────────────────────────────────────────────────────
-- (6) ❗هل الإجراءات صالحة؟ إن ظهر أي INVALID → هذا سبب فشل المهمّة.
--     الحل: ALTER ... COMPILE (أو إعادة تشغيل السكربت المعني).
SELECT object_name, object_type, status,
       TO_CHAR(last_ddl_time,'YYYY-MM-DD HH24:MI') AS last_changed
  FROM user_objects
 WHERE object_name IN ('RE_SEND_SMTP','RE_MAIL_DISPATCH','RE_MAIL_PKG','RE_MAIL_OUTBOX')
 ORDER BY object_name;

-- إن وُجد INVALID، أعد التجميع:
-- ALTER PROCEDURE RE_SEND_SMTP COMPILE;
-- ALTER PROCEDURE RE_MAIL_DISPATCH COMPILE;
-- ALTER PACKAGE   RE_MAIL_PKG COMPILE BODY;

-- ─────────────────────────────────────────────────────────────────────────────
-- (7) هل ما زال الـ ACL (إذن الشبكة) قائماً؟ إن فُقد → فشل UTL_SMTP بـ ORA-24247.
SELECT host, lower_port, upper_port, ace_order, principal, privilege
  FROM ( SELECT a.host, a.lower_port, a.upper_port, p.ace_order, p.principal,
                p.privilege
           FROM dba_host_aces p, dba_host_acl a   -- إن مُنع dba_*: استخدم user_network_acl_privileges
          WHERE a.acl_id = p.acl_id )
 WHERE UPPER(principal) = 'WKSP_MCW' OR host = 'smtp.office365.com'
 ORDER BY host, ace_order;
-- بديل مبسّط إن فشل أعلاه (صلاحيات):
-- SELECT host, lower_port, upper_port, privilege, status
-- FROM user_network_acl_privileges WHERE host = 'smtp.office365.com';

-- ─────────────────────────────────────────────────────────────────────────────
-- (8) اختبار يدوي مباشر: شغّل المعالجة الآن (خارج المهمّة).
--     • إن أرسلت بنجاح → الإرسال سليم، والمشكلة في "جدولة" المهمّة فقط (انظر 1/2).
--     • إن فشلت بخطأ → نسخ الخطأ يكشف السبب الجذري (SMTP/شبكة/كلمة مرور).
BEGIN RE_MAIL_DISPATCH; END;
/

-- ─────────────────────────────────────────────────────────────────────────────
-- (9) أدنى اختبار: RE_SEND_SMTP مباشرة — يعزل هل المشكلة في SMTP نفسه.
BEGIN
  RE_SEND_SMTP('593021f2.mcw.sa@emea.teams.ms', 'فحص تشخيصي مباشر',
    TO_CLOB('<p>اختبار بعد التوقّف</p>'));
END;
/

PROMPT >> 31_mail_diagnose.sql  نُفّذ. أرسل نتائج الأقسام 1 و2 و5 و6 و8 خصوصاً.
