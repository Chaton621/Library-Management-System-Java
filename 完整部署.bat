@echo off
setlocal
chcp 65001 >nul
pushd "%~dp0" || exit /b 1

echo Prepare an empty database with database/bootstrap.sql before starting the server.
call mvn clean install
set "BUILD_STATUS=%ERRORLEVEL%"
popd
exit /b %BUILD_STATUS%
