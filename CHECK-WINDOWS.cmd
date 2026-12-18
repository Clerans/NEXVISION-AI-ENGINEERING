@echo off
setlocal
pushd "%~dp0" || exit /b 1
where node.exe >nul 2>&1 || (echo Node.js is required. & goto failed)
node.exe scripts\check-candidate.js || goto failed
powershell.exe -NoProfile -File ".\tests\Test-ReleaseIntegrity.ps1" -NoWriteEvidence || goto failed
powershell.exe -NoProfile -File ".\1-install-global.ps1" -DryRun || goto failed
echo Local preflight passed. This does not install the toolkit or approve production.
popd
if /i not "%~1"=="--quiet" pause
exit /b 0
:failed
echo Preflight stopped. Review the message above.
popd
if /i not "%~1"=="--quiet" pause
exit /b 1
