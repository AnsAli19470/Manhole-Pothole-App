@echo off
echo Installing Flutter packages...
echo.

REM Try to find Flutter in common locations
set FLUTTER_PATH=

if exist "C:\flutter\bin\flutter.bat" (
    set FLUTTER_PATH=C:\flutter\bin\flutter.bat
    goto :found
)

if exist "C:\src\flutter\bin\flutter.bat" (
    set FLUTTER_PATH=C:\src\flutter\bin\flutter.bat
    goto :found
)

if exist "%LOCALAPPDATA%\flutter\bin\flutter.bat" (
    set FLUTTER_PATH=%LOCALAPPDATA%\flutter\bin\flutter.bat
    goto :found
)

REM Try using flutter command directly (if in PATH)
where flutter >nul 2>&1
if %errorlevel% == 0 (
    flutter pub get
    goto :end
)

echo Flutter not found in common locations.
echo.
echo Please either:
echo 1. Add Flutter to your PATH, OR
echo 2. Run this command manually: flutter pub get
echo 3. Use VS Code: Ctrl+Shift+P -^> "Flutter: Get Packages"
echo.
pause
exit /b 1

:found
echo Found Flutter at: %FLUTTER_PATH%
echo Running: %FLUTTER_PATH% pub get
echo.
call "%FLUTTER_PATH%" pub get
if %errorlevel% == 0 (
    echo.
    echo SUCCESS! Packages installed.
    echo All errors should now be resolved.
) else (
    echo.
    echo ERROR: Failed to install packages.
    echo Please check Flutter installation.
)
goto :end

:end
pause
