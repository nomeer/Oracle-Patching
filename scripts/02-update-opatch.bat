@echo off
call "%~dp000-set-env.bat"
echo CAUTION: This backs up and replaces %ORACLE_HOME%\OPatch.
set /p CONFIRM="Type YES to continue: "
if /i not "%CONFIRM%"=="YES" exit /b 1

if not exist "C:\Oracle\Backup" mkdir "C:\Oracle\Backup"
move "%ORACLE_HOME%\OPatch" "C:\Oracle\Backup\OPatch_old"
powershell -Command "Expand-Archive -Path '%OPATCH_ZIP%' -DestinationPath '%ORACLE_HOME%'"
"%ORACLE_HOME%\OPatch\opatch" version
echo Confirm version is 12.2.0.1.56 and %ORACLE_HOME%\OPatch\OPatch does NOT exist.
