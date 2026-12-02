@echo off
setlocal
set "PROJECT_ROOT=%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PROJECT_ROOT%scripts\bootstrap-gradle.ps1"
if errorlevel 1 exit /b %ERRORLEVEL%
set "GRADLE_HOME=%USERPROFILE%\.gradle\wrapper\dists\pealsegram\gradle-8.9-bin\gradle-8.9"
if not exist "%GRADLE_HOME%\bin\gradle.bat" (
  echo Gradle bootstrap did not produce the expected installation: %GRADLE_HOME% 1>&2
  exit /b 9
)
call "%GRADLE_HOME%\bin\gradle.bat" -p "%PROJECT_ROOT%" %*
exit /b %ERRORLEVEL%
