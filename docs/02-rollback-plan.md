# Rollback Plan

> Decide in advance how long you will troubleshoot before restoring from backup, and write that cutoff time down before starting Phase 1.

## Reverse-Order OPatch Rollback

CSPU fixes depend on the RU, so roll back **CSPU first, then RU**.

1. Stop listener, database, and services:
   ```bat
   lsnrctl stop
   sqlplus / as sysdba
   SHUTDOWN IMMEDIATE
   EXIT
   net stop msdtc
   net stop OracleVssWriter%ORACLE_SID%
   net stop OracleService%ORACLE_SID%
   ```
2. Roll back CSPU fixes, then RU:
   ```bat
   %ORACLE_HOME%\OPatch\opatch nrollback -id 40087473,40096495,40127726,40180925,40190781
   %ORACLE_HOME%\OPatch\opatch rollback -id 39898799
   ```
3. Restart service, open database, and run `datapatch -verbose` (required after rollback per READMEs).
4. Run verification queries (`scripts\06-verify.sql`).

## Full Restore Fallback

If OPatch rollback fails:
1. Ensure all Oracle services are stopped.
2. Restore Oracle Home from `<backup drive>\19c_home_unpatched`.
3. Restore the RMAN cold backup taken in Phase 1.
