-- =============================================================================
--  29_mail_verify.sql : استعلامات تحقّق ومراقبة لنظام البريد (شغّلها متى شئت)
--  لا تُنشئ شيئاً — مجرّد فحوصات. نفّذ كل استعلام على حدة.
-- =============================================================================

-- (أ) فحص فوري: ادفع رسالة اختبار للطابور ثم شغّل المعالجة يدوياً (دون انتظار الدقيقة)
INSERT INTO RE_MAIL_OUTBOX (to_addr, subject, body_html)
VALUES ('593021f2.mcw.sa@emea.teams.ms', 'فحص النظام المجدوَل ✅',
        TO_CLOB('<h2 style="color:#1f8a4c">الطابور والمهمّة يعملان</h2>'));
COMMIT;
BEGIN RE_MAIL_DISPATCH; END;
/
-- بعدها يجب أن تظهر الرسالة في Teams، وأن يصبح صفّها SENT (الاستعلام التالي).

-- (ب) حالة آخر 20 رسالة في الطابور
SELECT mail_id, to_addr, subject, status, attempts,
       TO_CHAR(created_at,'HH24:MI:SS') created_t,
       TO_CHAR(sent_at,'HH24:MI:SS')    sent_t,
       SUBSTR(last_error,1,80)          err
  FROM RE_MAIL_OUTBOX
 ORDER BY mail_id DESC
 FETCH FIRST 20 ROWS ONLY;

-- (ج) عدّادات سريعة (كم معلّق/مُرسَل/فاشل)
SELECT status, COUNT(*) cnt FROM RE_MAIL_OUTBOX GROUP BY status;

-- (د) هل المهمّة المجدوَلة مفعّلة وتعمل؟
SELECT job_name, enabled, state, run_count, failure_count,
       TO_CHAR(last_start_date,'YYYY-MM-DD HH24:MI:SS') last_run,
       TO_CHAR(next_run_date,'YYYY-MM-DD HH24:MI:SS')   next_run
  FROM user_scheduler_jobs
 WHERE job_name = 'RE_MAIL_DISPATCH_JOB';

-- (هـ) آخر تشغيلات المهمّة (للتأكد من عدم وجود أخطاء)
SELECT TO_CHAR(actual_start_date,'YYYY-MM-DD HH24:MI:SS') run_t,
       status, error#, SUBSTR(additional_info,1,120) info
  FROM user_scheduler_job_run_details
 WHERE job_name = 'RE_MAIL_DISPATCH_JOB'
 ORDER BY actual_start_date DESC
 FETCH FIRST 10 ROWS ONLY;

-- (و) هل المُشغّلات الستة مفعّلة؟ (يجب أن تكون كلها ENABLED)
SELECT trigger_name, status FROM user_triggers
 WHERE trigger_name LIKE 'RE_TRG_MAIL%' ORDER BY trigger_name;

-- (ز) الرسائل الفاشلة فقط (لتشخيص أي خلل)
SELECT mail_id, to_addr, subject, attempts, SUBSTR(last_error,1,200) err
  FROM RE_MAIL_OUTBOX WHERE status = 'FAILED' ORDER BY mail_id DESC;

-- (ح) إعادة جدولة رسائل فاشلة (تصفير المحاولات → تُلتقَط مجدداً)
-- UPDATE RE_MAIL_OUTBOX SET status='PENDING', attempts=0, last_error=NULL WHERE status='FAILED';
-- COMMIT;
