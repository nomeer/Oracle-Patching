SELECT patch_id, action, status, description FROM dba_registry_sqlpatch ORDER BY action_time;
SELECT comp_id, status FROM dba_registry;
SELECT COUNT(*) AS invalid_post_count FROM dba_objects WHERE status = 'INVALID';
EXIT;
