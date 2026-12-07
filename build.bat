@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title WiFi 产测台 - 一键编译

echo ==============================================
echo    WiFi 产测台 编译脚本   Android 14 / SDK 34
echo ==============================================
cd /d "%~dp0"
echo 项目目录: %cd%
echo.

where java >nul 2>nul
if errorlevel 1 (
  echo [X] 没找到 java，请先安装 JDK 17
  echo     下载: https://adoptium.net/temurin/releases/?version=17
  pause & exit /b 1
)
for /f "tokens=*" %%v in ('java -version 2^>^1') do (
  echo [i] Java: %%v
  goto :javadone
)
:javadone
echo.

set "RUNNER="
if exist "gradlew" if exist "gradle\wrapper\gradle-wrapper.jar" (
  echo [i] 使用自带 Gradle Wrapper
  set "RUNNER=gradlew"
) else (
  echo [!] 缺少 gradle-wrapper.jar，改从 Maven 下载引导包...
  if not exist "%USERPROFILE%\.gradle\wrapper" mkdir "%USERPROFILE%\.gradle\wrapper"
  set "BOOT=%USERPROFILE%\.gradle\wrapper\bootstrap.jar"
  set "OK="
  for %%V in (8.7 8.5 8.4) do (
    if not defined OK (
      echo [i] 尝试下载 gradle-wrapper-%%V.jar ...
      powershell -Command "try { Invoke-WebRequest -Uri 'https://repo1.maven.org/maven2/org/gradle/gradle-wrapper/%%V/gradle-wrapper-%%V.jar' -OutFile '%BOOT%' -ErrorAction Stop; exit 0 } catch { exit 1 }"
      if exist "%BOOT%" set "OK=1"
    )
  )
  if not defined OK ( echo [X] 引导包下载失败，请检查网络 & pause & exit /b 1 )
  set "RUNNER=java -jar %BOOT%"
  echo [i] 引导包就绪
)

echo.
echo [i] 开始编译（首次需下载 Gradle+依赖 约300MB，请耐心等）...
echo.
%RUNNER% :app:assembleDebug --stacktrace --no-daemon
if errorlevel 1 ( echo. & echo [X] 编译失败，请把红色报错整段发我 & pause & exit /b 1 )

set "APK=app\build\outputs\apk\debug\app-debug.apk"
if not exist "%APK%" ( echo [X] 未生成 APK & pause & exit /b 1 )

copy /y "%APK%" "WifiTester-v1.2.0-debug.apk" >nul
echo.
echo ==============================================
echo   [OK] 编译完成
echo   APK: %cd%\WifiTester-v1.2.0-debug.apk
echo ==============================================
echo.
echo 装到手机:  adb install -r WifiTester-v1.2.0-debug.apk
echo.
pause
