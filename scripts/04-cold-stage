@echo off
call "%~dp000-set-env.bat"
echo CAUTION: This shuts down %ORACLE_SID%, takes an RMAN cold backup, and copies %ORACLE_HOME%.
set /p CONFIRM="Type YES to start downtime and backup: "
if /i not "%CONFIRM%"=="YES" exit /b 1

echo %date% %time% - Starting Phase 1 Backup
lsnrctl stop
(
  echo SHUTDOWN IMMEDIATE
  echo STARTUP MOUNT
  echo EXIT
) | sqlplus / as sysdba

(
  echo BACKUP DATABASE;
  echo EXIT
) | rman target /

(
  echo SHUTDOWN IMMEDIATE
  echo EXIT
) | sqlplus / as sysdba

robocopy "%ORACLE_HOME%" "%BACKUP_DRIVE%\19c_home_unpatched" /E /R:1 /W:1
echo %date% %time% - Phase 1 Backup complete.
