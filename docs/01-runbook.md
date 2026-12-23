# Patch Runbook: Oracle 19c to 19.33 (RU + CSPU), Windows

> Run **everything** in a Command Prompt opened as **Administrator**.

## Phase 0: Before the Window (No Downtime)

1. Get written approval for the maintenance window (request **4 hours**) and notify application owners.
2. Set session variables (or edit and call `scripts\00-set-env.bat`):
   ```bat
   set ORACLE_HOME=<production Oracle home>
   set ORACLE_SID=<production SID>
   set PATH=%ORACLE_HOME%\bin;%ORACLE_HOME%\perl\bin;%PATH%
   set PERL5LIB=
   ```
3. Run read-only pre-checks (`scripts\01-prechecks.bat` and `scripts\01-prechecks.sql`):
   ```bat
   where echo
   dir %ORACLE_HOME%\echo
   sc qc OracleService%ORACLE_SID%
   %ORACLE_HOME%\OPatch\opatch lspatches
   %ORACLE_HOME%\OPatch\opatch lsinventory
   dir C:\ | findstr /i "free"
   ```
   ```sql
   SELECT log_mode FROM v$database;
   SELECT comp_id, status FROM dba_registry;
   SELECT COUNT(*) FROM dba_objects WHERE status = 'INVALID';
   SELECT comp_id FROM dba_registry WHERE comp_id = 'JAVAVM';
   ```
   **What to look for:**
   - `where echo` finds nothing. If found, rename it: `ren <path>\echo echo.stray_backup`.
   - `sc qc` points to `%ORACLE_HOME%`.
   - Note `log_mode` (e.g., `NOARCHIVELOG` determines cold backup requirement).
   - Record invalid object count as baseline.
   - Free disk space of **10–15 GB or more** for rollback copies.

4. Update OPatch (replaces the patching tool; keep backup until patching completes):
   ```bat
   mkdir C:\Oracle\Backup
   move %ORACLE_HOME%\OPatch C:\Oracle\Backup\OPatch_old
   powershell -Command "Expand-Archive -Path '<path>\p6880880_190000_MSWIN-x86-64.zip' -DestinationPath '%ORACLE_HOME%'"
   %ORACLE_HOME%\OPatch\opatch version
   ```
   Confirm version is **`12.2.0.1.56`**. If `%ORACLE_HOME%\OPatch\OPatch` exists, the zip extracted one level too deep.

5. Extract each patch zip into its own folder and run read-only conflict checks:
   ```bat
   cd <RU folder>
   %ORACLE_HOME%\OPatch\opatch prereq CheckConflictAgainstOHWithDetail -ph .\39898799

   cd <CSPU folder>
   %ORACLE_HOME%\OPatch\opatch prereq CheckConflictAgainstOHWithDetail -ph .\40375216
   ```
   *(The CSPU check may report that it requires the RU; this is expected until RU `39898799` is applied. Use `40375216` with OJVM because `JAVAVM` is installed.)*

---

## Phase 1: Backup (Downtime Starts)

> **Caution:** Shuts the database down and drops all connections. Always use `SHUTDOWN IMMEDIATE` (never `ABORT`) for a clean cold backup.

```bat
lsnrctl stop
sqlplus / as sysdba
SHUTDOWN IMMEDIATE
STARTUP MOUNT
EXIT
```

> **Caution:** Heavy I/O and requires space roughly equal to database size. Back up to a **different drive**.

```bat
rman target /
BACKUP DATABASE;
EXIT
```

> **Caution:** Copies the entire Oracle home (~10 GB+). Verify destination space first.

```bat
sqlplus / as sysdba
SHUTDOWN IMMEDIATE
EXIT
robocopy %ORACLE_HOME% <backup drive>\19c_home_unpatched /E /R:1 /W:1
```

If virtualized, take a VM snapshot **in addition to** (not instead of) the RMAN/robocopy backups. Record elapsed time.

---

## Phase 2: Stop Everything Running from the Home

```bat
net start | findstr /i ora
net stop msdtc
net stop OracleVssWriter%ORACLE_SID%
net stop OracleService%ORACLE_SID%
```

Stop any other Oracle service listed by `net start | findstr /i ora`. Windows locks files in use.

---

## Phase 3: Apply Release Update (`39898799`)

> **Caution:** Modifies the Oracle home. If it fails halfway, read the error and the README's Known Issues section before retrying.

```bat
echo %date% %time%
cd <RU folder>\39898799
%ORACLE_HOME%\OPatch\opatch apply
echo %date% %time%
```

Confirm output ends with **`OPatch succeeded`**.

---

## Phase 4: Start Up and Load RU SQL

```bat
net start OracleService%ORACLE_SID%
sqlplus / as sysdba
STARTUP
EXIT
```

*(Harmless if `ORA-01081: cannot start already-running ORACLE` appears.)*

> **Caution:** `datapatch` modifies the data dictionary. Run only after `opatch apply` succeeded, with the database open. Do not interrupt.

```bat
echo %date% %time%
%ORACLE_HOME%\OPatch\datapatch -verbose
echo %date% %time%
```

*(Took ~19 minutes in test.)* Confirm `dba_registry_sqlpatch` shows `39898799 APPLY SUCCESS` before proceeding.

---

## Phase 5: Apply CSPU (`40375216`)

> **Caution:** Second shutdown/downtime. Repeat Phase 2 so no Oracle services hold file locks.

```bat
lsnrctl stop
sqlplus / as sysdba
SHUTDOWN IMMEDIATE
EXIT
net stop msdtc
net stop OracleVssWriter%ORACLE_SID%
net stop OracleService%ORACLE_SID%
```

Run from the **parent folder** containing `40375216`:

```bat
cd <CSPU folder>
%ORACLE_HOME%\OPatch\opatch napply 40375216
```

Expect **5 fixes** installed: `40087473`, `40096495`, `40127726`, `40180925`, `40190781`. OPatch will skip `40093770` because none of its components are in the home (normal).

---

## Phase 6: Start Up, Datapatch, Recompile

```bat
net start OracleService%ORACLE_SID%
sqlplus / as sysdba
STARTUP
EXIT
%ORACLE_HOME%\OPatch\datapatch -verbose
```

*(Finished in ~2 minutes in test with "No interim patches need to be applied" — normal because CSPU fixes were binary-only.)*

> **Caution:** `utlrp.sql` can use high CPU. Run **only** if invalid object count grew above baseline.

```bat
sqlplus / as sysdba
@?/rdbms/admin/utlrp.sql
EXIT
lsnrctl start
```

---

## Phase 7: Verify (Read-Only)

Run `scripts\06-verify.bat` and `scripts\06-verify.sql`:

- `opatch lspatches` lists RU `39898799` and the 5 CSPU fixes.
- `dba_registry_sqlpatch` shows `39898799 APPLY SUCCESS` (CSPU has no row if binary-only).
- Every component in `dba_registry` is `VALID` or `OPTION OFF`.
- Invalid object count is at or below baseline.
- Application connection succeeds.
