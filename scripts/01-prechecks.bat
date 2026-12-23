@echo off
call "%~dp000-set-env.bat"
echo === Read-Only Pre-Checks ===
echo [1] Checking for stray echo files...
where echo
dir "%ORACLE_HOME%\echo"
echo.
echo [2] Verifying Oracle service path...
sc qc OracleService%ORACLE_SID%
echo.
echo [3] Current OPatch patches and inventory...
"%ORACLE_HOME%\OPatch\opatch" lspatches
"%ORACLE_HOME%\OPatch\opatch" lsinventory
echo.
echo [4] Checking free disk space on C:\...
dir C:\ | findstr /i "free"
echo.
echo Now run: sqlplus / as sysdba @"%~dp001-prechecks.sql"
