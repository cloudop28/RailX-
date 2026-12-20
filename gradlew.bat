@echo off
REM Generate the official wrapper JAR once with: gradle wrapper --gradle-version 8.13
if exist "%~dp0gradle\wrapper\gradle-wrapper.jar" (
  java -classpath "%~dp0gradle\wrapper\gradle-wrapper.jar" org.gradle.wrapper.GradleWrapperMain %*
  exit /b %ERRORLEVEL%
)
where gradle >nul 2>nul
if %ERRORLEVEL% EQU 0 (
  gradle %*
  exit /b %ERRORLEVEL%
)
echo Gradle is not installed and gradle-wrapper.jar is not present.
echo Install Gradle 8.13, then run: gradle wrapper --gradle-version 8.13
echo See README.md.
exit /b 1
