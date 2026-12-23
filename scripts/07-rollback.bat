@echo off
call "%~dp000-set-env.bat"
echo CAUTION: This rolls back CSPU (5 fixes) FIRST, then RU 39898799.
set /p CONFIRM="Type ROLLBACK to proceed: "
if /i not "%CONFIRM%"=="ROLLBACK" exit /b 1

lsnrctl stop
(
  echo SHUTDOWN IMMEDIATE
  echo EXIT
) | sqlplus / as sysdba

net stop msdtc
net stop OracleVssWriter%ORACLE_SID%
net stop OracleService%ORACLE_SID%

echo === Rolling back CSPU fixes ===
"%ORACLE_HOME%\OPatch\opatch" nrollback -id 40087473,40096495,40127726,40180925,40190781
echo === Rolling back RU 39898799 ===
"%ORACLE_HOME%\OPatch\opatch" rollback -id 39898799

echo Next: Start OracleService%ORACLE_SID%, open DB, run datapatch -verbose, and verify.
