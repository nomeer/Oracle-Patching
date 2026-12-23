@echo off
call "%~dp000-set-env.bat"
echo === Currently running Oracle services ===
net start | findstr /i ora
echo.
set /p CONFIRM="Type YES to stop msdtc, OracleVssWriter%ORACLE_SID%, and OracleService%ORACLE_SID%: "
if /i not "%CONFIRM%"=="YES" exit /b 1

net stop msdtc
net stop OracleVssWriter%ORACLE_SID%
net stop OracleService%ORACLE_SID%
echo.
echo === Remaining Oracle services (stop any others from this home) ===
net start | findstr /i ora
