@echo off
setlocal
cd /d "%~dp0"

set "GRADLE_VERSION=8.9"
set "TOOLS_DIR=%CD%\.build-tools"
set "GRADLE_HOME=%TOOLS_DIR%\gradle-%GRADLE_VERSION%"
set "GRADLE_BAT=%GRADLE_HOME%\bin\gradle.bat"

if not defined JAVA_HOME (
    echo [ERROR] JAVA_HOME is not set.
    exit /b 1
)
set "PATH=%JAVA_HOME%\bin;%PATH%"

if not defined ANDROID_HOME set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
set "ANDROID_SDK_ROOT=%ANDROID_HOME%"

if not exist "%ANDROID_HOME%\platforms\android-35\android.jar" (
    echo [ERROR] Android SDK Platform 35 missing.
    exit /b 1
)

if not exist "%ANDROID_HOME%\build-tools\35.0.0" (
    echo [ERROR] Android Build Tools 35.0.0 missing.
    exit /b 1
)

if not exist "%GRADLE_BAT%" (
    if not exist "%TOOLS_DIR%" mkdir "%TOOLS_DIR%"
    echo Downloading Gradle %GRADLE_VERSION%...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $zip=Join-Path '%TOOLS_DIR%' 'gradle.zip'; Invoke-WebRequest 'https://services.gradle.org/distributions/gradle-%GRADLE_VERSION%-bin.zip' -OutFile $zip; Expand-Archive -LiteralPath $zip -DestinationPath '%TOOLS_DIR%' -Force; Remove-Item $zip -Force"
    if errorlevel 1 (
        echo [ERROR] Gradle download failed.
        exit /b 1
    )
)

>local.properties echo sdk.dir=%ANDROID_HOME:\=\\%

echo.
echo Building Water Bill APK...
call "%GRADLE_BAT%" --no-daemon assembleDebug

if errorlevel 1 (
    echo [ERROR] Gradle build failed.
    pause
    exit /b 1
)

if not exist output mkdir output
copy /y "app\build\outputs\apk\debug\app-debug.apk" "output\WaterBill_A52s.apk"

if errorlevel 1 (
    echo [ERROR] APK copy failed.
    pause
    exit /b 1
)

echo.
echo [SUCCESS] output\WaterBill_A52s.apk
pause
