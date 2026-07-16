-- =============================================================================
--  33_chain_diagnose.sql : لماذا توقّف "إدراج" الأحداث في الطابور منذ 12 يونيو؟
--  -----------------------------------------------------------------------------
--  ثبَت أن المهمّة سليمة (2564 تشغيلة، 0 فشل) لكن لا رسائل جديدة في الطابور منذ
--  2026-06-12 18:28. إذن الانقطاع قبل الطابور: المُشغّلات أو وصول البيانات للقاعدة.
--  نفّذ كل استعلام على حدة وأرسل النتائج.
-- =============================================================================

-- ─────────────────────────────────────────────────────────────────────────────
-- (1) ❗هل المُشغّلات الستة مفعّلة وصالحة؟
--     STATUS يجب ENABLED. لو DISABLED → لا تُدرج شيئاً (الحل: ENABLE).
--     لو أي مُشغّل غير موجود → لم يُعَد إنشاؤه.
SELECT trigger_name, status, table_name
  FROM user_triggers
 WHERE trigger_name LIKE 'RE_TRG_MAIL%'
 ORDER BY trigger_name;

-- ─────────────────────────────────────────────────────────────────────────────
-- (2) ❗هل الحزمة والإجراءات صالحة (VALID)؟ أي INVALID = السبب.
SELECT object_name, object_type, status,
       TO_CHAR(last_ddl_time,'YYYY-MM-DD HH24:MI') AS last_changed
  FROM user_objects
 WHERE object_name IN ('RE_SEND_SMTP','RE_MAIL_DISPATCH','RE_MAIL_PKG')
 ORDER BY object_name;

-- أخطاء التجميع إن وُجدت (يجب أن يكون فارغاً):
SELECT name, type, line, SUBSTR(text,1,120) AS err
  FROM user_errors
 WHERE name IN ('RE_MAIL_PKG','RE_SEND_SMTP','RE_MAIL_DISPATCH')
 ORDER BY name, sequence;

-- ─────────────────────────────────────────────────────────────────────────────
-- (3) ❗❗الأهم: هل تصل بيانات جديدة للقاعدة أصلاً منذ 12 يونيو؟
--     إن كان MAX(created_at) ≤ 2026-06-12 18:28 لكلّ الجداول →
--     فالواجهة (Next.js) لا تصل القاعدة عبر ORDS → "توقفت المزامنة" = المشكلة هنا،
--     لا في البريد. (تحقّق رابط الـ API/ORDS وحالته.)
--     وإن كان أحدث من ذلك → البيانات تصل، فالمشكلة في المُشغّلات (انظر 1/2).
SELECT 'RE_USERS'    AS tbl, COUNT(*) AS total,
       TO_CHAR(MAX(created_at),'YYYY-MM-DD HH24:MI') AS last_created FROM RE_USERS
UNION ALL
SELECT 'RE_MESSAGES', COUNT(*),
       TO_CHAR(MAX(created_at),'YYYY-MM-DD HH24:MI') FROM RE_MESSAGES;

-- (إن كانت RE_APPLICATIONS/RE_DONATIONS/RE_DOCUMENTS فيها created_at، أضِفها بنفس النمط)

-- ─────────────────────────────────────────────────────────────────────────────
-- (4) ❗اختبار السلسلة مباشرةً: استدعِ send_event يدوياً → هل يظهر صفّ في الطابور؟
--     • ظهر صفّ جديد → السلسلة (send_event→الطابور) سليمة، فالمشكلة أن المُشغّلات
--       لا تُستدعى (لا أحداث تصل / مُشغّلات معطّلة).
--     • خطأ → send_event/الحزمة معطوبة (انظر القسم 2).
BEGIN
  RE_MAIL_PKG.send_event(
    'USER_REGISTER',
    'اختبار السلسلة المباشر',
    RE_MAIL_PKG.html_doc('اختبار', 'فحص سلسلة الإدراج',
       RE_MAIL_PKG.kv('ملاحظة','هذا اختبار يدوي للسلسلة')));
  COMMIT;
END;
/

-- يجب أن يظهر صفّ جديد بعنوان "اختبار السلسلة المباشر" بحالة PENDING ثم SENT:
SELECT mail_id, subject, status, attempts,
       TO_CHAR(created_at,'YYYY-MM-DD HH24:MI:SS') AS created_t,
       SUBSTR(last_error,1,120) AS err
  FROM RE_MAIL_OUTBOX
 ORDER BY mail_id DESC
 FETCH FIRST 5 ROWS ONLY;

-- ─────────────────────────────────────────────────────────────────────────────
-- (5) اختبار المُشغّل فعلياً: أدرِج مستخدم تجريبي ثم تحقّق من الطابور ثم احذفه.
--     (عدّل القيم بما يوافق قيوداً غير فارغة لديك إن لزم.)
/*
INSERT INTO RE_USERS (full_name, email, phone, user_type, status)
VALUES ('اختبار المُشغّل', 'trigger_test@example.com', '0500000000', 'BENEFICIARY', 'PENDING');
COMMIT;
-- تحقّق: يجب أن يظهر صفّ "تسجيل جديد: مستفيد — اختبار المُشغّل" في الطابور
SELECT mail_id, subject, status FROM RE_MAIL_OUTBOX ORDER BY mail_id DESC FETCH FIRST 3 ROWS ONLY;
-- نظّف:
DELETE FROM RE_USERS WHERE email = 'trigger_test@example.com';
COMMIT;
*/

PROMPT >> 33_chain_diagnose.sql  نُفّذ. أرسل نتائج (1) و(2) و(3) و(4) خصوصاً.
