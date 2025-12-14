@echo off
echo === Cleaning Flutter Build ===
call flutter clean

echo.
echo === Cleaning Gradle Cache ===
cd android
call gradlew clean
cd ..

echo.
echo === Getting Flutter Dependencies ===
call flutter pub get

echo.
echo === Rebuilding Android ===
call flutter build apk --debug

echo.
echo === Done! Now try running the app ===
pause
