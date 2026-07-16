-- =============================================================================
--  40_provision_new_workspace.sql : إنشاء سكيمة/مساحة مخصّصة WKSP_REHAB للمنصة
--  -----------------------------------------------------------------------------
--  يُنفَّذ بحساب  ADMIN  على قاعدة ATP (نفس الخادم).
--  عزل تام عن نظام الجمعية (WKSP_FINANCE/WKSP_MCW) — صفر تصادم مع جداول SEC_/BEN_.
--
--  ⚙️ الأسماء (عدّلها هنا فقط إن رغبت — واستخدم نفسها في 41 وفي روابط الواجهة):
--     السكيمة  : WKSP_REHAB
--     المساحة  : REHAB
--     مسار ORDS: rehab        →  /ords/rehab/...
-- =============================================================================

-- ── 1) إنشاء السكيمة الجديدة + الصلاحيات ─────────────────────────────────────
CREATE USER WKSP_REHAB IDENTIFIED BY "ضع_كلمة_مرور_قوية_12حرفاً#2026"
  DEFAULT TABLESPACE DATA
  QUOTA UNLIMITED ON DATA;

GRANT CONNECT, RESOURCE, DWROLE TO WKSP_REHAB;
GRANT CREATE VIEW, CREATE PROCEDURE, CREATE TRIGGER, CREATE SEQUENCE,
      CREATE TABLE, CREATE TYPE, CREATE SYNONYM, CREATE JOB, CREATE MATERIALIZED VIEW
   TO WKSP_REHAB;

-- حِزم البريد (غالباً متاحة عبر PUBLIC، نمنحها صراحةً احتياطاً)
GRANT EXECUTE ON UTL_SMTP   TO WKSP_REHAB;
GRANT EXECUTE ON UTL_TCP    TO WKSP_REHAB;
GRANT EXECUTE ON UTL_RAW    TO WKSP_REHAB;
GRANT EXECUTE ON UTL_ENCODE TO WKSP_REHAB;
GRANT EXECUTE ON DBMS_LOB   TO WKSP_REHAB;

-- ── 2) تمكين REST للسكيمة بمسار خاص (alias = rehab) ──────────────────────────
BEGIN
  ORDS_ADMIN.ENABLE_SCHEMA(
    p_enabled             => TRUE,
    p_schema              => 'WKSP_REHAB',
    p_url_mapping_type    => 'BASE_PATH',
    p_url_mapping_pattern => 'rehab',      -- ← يظهر في الرابط /ords/rehab/
    p_auto_rest_auth      => FALSE);
  COMMIT;
END;
/

-- ── 3) ACL للبريد (UTL_SMTP) للسكيمة الجديدة ─────────────────────────────────
--     نداءان منفصلان: connect مع المنفذ 587، وresolve بلا منفذ (وإلا ORA-24244).
BEGIN
  DBMS_NETWORK_ACL_ADMIN.APPEND_HOST_ACE(
    host => 'smtp.office365.com', lower_port => 587, upper_port => 587,
    ace  => xs$ace_type(privilege_list => xs$name_list('connect'),
                        principal_name => 'WKSP_REHAB', principal_type => xs_acl.ptype_db));
END;
/
BEGIN
  DBMS_NETWORK_ACL_ADMIN.APPEND_HOST_ACE(
    host => 'smtp.office365.com',
    ace  => xs$ace_type(privilege_list => xs$name_list('resolve'),
                        principal_name => 'WKSP_REHAB', principal_type => xs_acl.ptype_db));
END;
/

-- ── 4) إنشاء مساحة APEX وربطها بالسكيمة (اختياري للإدارة؛ المنصة تعمل بلا APEX) ─
BEGIN
  APEX_INSTANCE_ADMIN.ADD_WORKSPACE(
    p_workspace      => 'REHAB',
    p_primary_schema => 'WKSP_REHAB');
END;
/

-- ── 5) منح SELECT مؤقّت على بيانات WKSP_MCW للسكيمة الجديدة (لنسخ البيانات) ────
BEGIN
  FOR t IN (SELECT table_name FROM dba_tables
             WHERE owner = 'WKSP_MCW'
               AND (table_name LIKE 'RE\_%' ESCAPE '\' OR table_name LIKE 'SEC\_%' ESCAPE '\')) LOOP
    EXECUTE IMMEDIATE 'GRANT SELECT ON WKSP_MCW."'||t.table_name||'" TO WKSP_REHAB';
  END LOOP;
END;
/

PROMPT >> 40 تم: السكيمة WKSP_REHAB + REST(/ords/rehab) + ACL البريد + منح النسخ.
PROMPT >> التالي: اتصل بحساب WKSP_REHAB وأعد تشغيل سكربتات البناء، ثم شغّل 41.
