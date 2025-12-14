@echo off
echo ============================================
echo Firebase Android Configuration Diagnostic
echo ============================================
echo.

echo [1/5] Checking google-services.json exists...
if exist "android\app\google-services.json" (
    echo     ✅ FOUND: android\app\google-services.json
) else (
    echo     ❌ MISSING: android\app\google-services.json
)
echo.

echo [2/5] Cleaning build artifacts...
call flutter clean
echo.

echo [3/5] Getting dependencies...
call flutter pub get
echo.

echo [4/5] Rebuilding with verbose logging...
call flutter build apk --debug --verbose
echo.

echo [5/5] Checking generated Firebase resources...
if exist "build\app\generated\res\google-services\debug\values\values.xml" (
    echo     ✅ FOUND: Google Services generated resources
    echo.
    echo     Contents:
    type "build\app\generated\res\google-services\debug\values\values.xml"
) else (
    echo     ❌ MISSING: Google Services resources were not generated
)
echo.

echo ============================================
echo Diagnostic complete!
echo ============================================
echo.
echo Next step: Run 'flutter run' and check logs for:
echo   ✅ Firebase initialized successfully
echo   📱 Project ID: ug26project2
echo   🔑 App ID: 1:50459941616:android:9a20d814a9918e16ed4035
echo.
pause
