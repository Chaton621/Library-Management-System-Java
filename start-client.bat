@echo off
setlocal
chcp 65001 >nul
pushd "%~dp0" || exit /b 1

call mvn -pl client compile javafx:run
set "CLIENT_STATUS=%ERRORLEVEL%"
popd
exit /b %CLIENT_STATUS%
