@echo off
call "%~dp000-set-env.bat"
echo === OPatch Installed Patches ===
"%ORACLE_HOME%\OPatch\opatch" lspatches
echo.
echo === Database Registry Verification ===
sqlplus / as sysdba @"%~dp006-verify.sql"
