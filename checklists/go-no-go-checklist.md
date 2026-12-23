# Maintenance Window Go / No-Go Checklist

- [ ] Written approval received for **4-hour** maintenance window.
- [ ] Application owners notified of downtime start and expected end.
- [ ] Maximum troubleshooting / rollback cutoff time agreed and written down: `____________`
- [ ] `ORACLE_HOME` and `ORACLE_SID` verified in `scripts/00-set-env.bat`.
- [ ] `where echo` returns nothing (any stray `echo` file renamed to `echo.stray_backup`).
- [ ] `sc qc OracleService%ORACLE_SID%` points to the expected `%ORACLE_HOME%`.
- [ ] `log_mode` recorded: `NOARCHIVELOG` / `ARCHIVELOG`.
- [ ] Baseline invalid object count recorded: `____________`
- [ ] `JAVAVM` component confirmed installed (`40375216` with OJVM is required).
- [ ] At least **10–15 GB** free space on `%ORACLE_HOME%` drive for rollback copies.
- [ ] Separate backup drive has space for full RMAN database backup + ~10 GB Oracle Home copy.
- [ ] OPatch updated to **12.2.0.1.56** (and old OPatch backed up to `C:\Oracle\Backup\OPatch_old`).
- [ ] Both patch zips extracted and conflict checks reviewed.
