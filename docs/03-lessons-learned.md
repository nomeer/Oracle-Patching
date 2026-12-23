# Lessons Learned (From Test Environment)

| Finding | Impact | Action Taken |
| :--- | :--- | :--- |
| **Datapatch order** | Earlier notes had `datapatch` in two ambiguous spots. | Fixed order: RU → `datapatch` → CSPU → `datapatch`. |
| **Stray `echo` file** | Can interfere with OPatch scripts on Windows. | Added `where echo` and `dir %ORACLE_HOME%\echo` to pre-checks; rename to `echo.stray_backup` if found. |
| **Cold backup state** | RMAN cold backup in `NOARCHIVELOG` requires `STARTUP MOUNT`. | First code block of Phase 1 explicitly runs `SHUTDOWN IMMEDIATE` then `STARTUP MOUNT`. |
| **OPatch zip nesting** | Extracting into `%ORACLE_HOME%` can create `%ORACLE_HOME%\OPatch\OPatch`. | Explicitly verify `opatch version` (`12.2.0.1.56`) and check folder depth. |
| **Skipped CSPU fix** | `40093770` is skipped during `napply`. | Expected behavior because none of its components are installed. |
| **CSPU datapatch message** | "No interim patches need to be applied" after CSPU. | Expected behavior because those 5 CSPU fixes were binary-only. |
| **Hardcoded paths** | Test home (`C:\app\oracle\product\19.0.0\dbhome_1`) and SID (`PRIMACRM`) differ from prod. | Parameterized once in `scripts\00-set-env.bat`. |
| **Rollback order** | Rolling back RU first fails or corrupts dependencies. | Reverse order enforced: CSPU (`nrollback`) first, then RU (`rollback`). |
