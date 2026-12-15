@echo off
setlocal
chcp 65001 >nul
pushd "%~dp0" || exit /b 1

set "PORT=9090"
if not "%~1"=="" set "PORT=%~1"
call mvn -pl server compile exec:java "-Dexec.mainClass=com.library.server.ServerMain" "-Dexec.args=%PORT%"
set "SERVER_STATUS=%ERRORLEVEL%"
popd
exit /b %SERVER_STATUS%
