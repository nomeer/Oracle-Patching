SELECT log_mode FROM v$database;
SELECT comp_id, status FROM dba_registry;
SELECT COUNT(*) AS invalid_baseline_count FROM dba_objects WHERE status = 'INVALID';
SELECT comp_id FROM dba_registry WHERE comp_id = 'JAVAVM';
EXIT;
