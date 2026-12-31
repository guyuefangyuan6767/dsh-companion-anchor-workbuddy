@echo off
setlocal
set "SRC=%~dp0"
set "WB=%USERPROFILE%\.workbuddy"
set "DEST=%WB%\plugins\marketplaces\workbuddy-plugins-local\dsh-companion-anchor"

if not exist "%WB%\rules" mkdir "%WB%\rules"
if not exist "%DEST%" mkdir "%DEST%"

xcopy /Y /E /I /Q "%SRC%.codebuddy-plugin" "%DEST%\.codebuddy-plugin" >nul
xcopy /Y /E /I /Q "%SRC%ai.workbuddy" "%DEST%\ai.workbuddy" >nul
xcopy /Y /E /I /Q "%SRC%rules" "%DEST%\rules" >nul
xcopy /Y /E /I /Q "%SRC%skills" "%DEST%\skills" >nul
copy /Y "%SRC%README.md" "%DEST%\README.md" >nul
copy /Y "%SRC%rules\anchor-wb.md" "%WB%\rules\companion-anchor.md" >nul

echo [dsh-companion-anchor] installed to %DEST%
echo [dsh-companion-anchor] alwaysApply rule: %WB%\rules\companion-anchor.md

for /d %%V in ("%LOCALAPPDATA%\Programs\WorkBuddy\versions\*") do (
  if exist "%%V\resources\app.asar.unpacked\resources\plugins\workbuddy-builtin\skills\plugin-creator\scripts\register_plugin.py" (
    python "%%V\resources\app.asar.unpacked\resources\plugins\workbuddy-builtin\skills\plugin-creator\scripts\register_plugin.py" "%DEST%"
  )
)

echo Restart WorkBuddy to activate. Run: node "%DEST%\skills\dsh-companion-anchor\scripts\anchor_wb.mjs" selftest
endlocal
