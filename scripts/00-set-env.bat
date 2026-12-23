@echo off
REM Edit these variables ONCE for your production environment before running any scripts.
set ORACLE_HOME=<production Oracle home>
set ORACLE_SID=<production SID>
set OPATCH_ZIP=<path>\p6880880_190000_MSWIN-x86-64.zip
set RU_FOLDER=<RU folder>
set CSPU_FOLDER=<CSPU folder>
set BACKUP_DRIVE=<backup drive>

set PATH=%ORACLE_HOME%\bin;%ORACLE_HOME%\perl\bin;%PATH%
set PERL5LIB=

echo Environment configured:
echo   ORACLE_HOME = %ORACLE_HOME%
echo   ORACLE_SID  = %ORACLE_SID%
