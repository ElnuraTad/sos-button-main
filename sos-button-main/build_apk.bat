@echo off
REM Build a release APK and copy it to the project root for easy sharing.
REM Run this from anywhere — it cd's to the script folder first.

cd /d "%~dp0"

echo === flutter pub get ===
call flutter pub get || goto :error

echo === flutter build apk --release ===
call flutter build apk --release || goto :error

echo === Copying APK to project root ===
copy /Y "build\app\outputs\flutter-apk\app-release.apk" "sos_button.apk"

echo.
echo SUCCESS. APK is at:
echo    %CD%\sos_button.apk
echo.
echo Send that file to her phone, open it, allow install from unknown sources.
exit /b 0

:error
echo.
echo BUILD FAILED. See output above.
exit /b 1
