@echo off
call "%~dp000-set-env.bat"
echo === RU Conflict Check (39898799) ===
cd /d "%RU_FOLDER%"
"%ORACLE_HOME%\OPatch\opatch" prereq CheckConflictAgainstOHWithDetail -ph .\39898799
echo.
echo === CSPU Conflict Check (40375216) ===
cd /d "%CSPU_FOLDER%"
"%ORACLE_HOME%\OPatch\opatch" prereq CheckConflictAgainstOHWithDetail -ph .\40375216
echo Note: CSPU may state it requires the RU until RU 39898799 is applied.
