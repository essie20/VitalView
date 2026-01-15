@echo off
REM ============================================================================
REM VitalView Release Packaging Script
REM ============================================================================
REM This script builds VitalView in Release mode and packages it with all
REM required Qt dependencies for standalone distribution.
REM
REM Prerequisites:
REM   - Qt 6.x installed with MinGW
REM   - Qt bin directory in PATH (for windeployqt)
REM   - CMake installed
REM
REM Usage:
REM   package_release.bat
REM
REM Output:
REM   Creates VitalView_v1.0.zip in the release/ directory
REM ============================================================================

setlocal EnableDelayedExpansion

REM --- Configuration ---
set PROJECT_NAME=VitalView
set VERSION=1.0
set QT_PATH=C:\Qt\6.10.1\mingw_64
set BUILD_DIR=build_release
set RELEASE_DIR=release
set OUTPUT_ZIP=%PROJECT_NAME%_v%VERSION%.zip

REM --- Colors for output (Windows 10+) ---
set GREEN=[92m
set RED=[91m
set YELLOW=[93m
set NC=[0m

echo.
echo %GREEN%============================================================================%NC%
echo %GREEN%  VitalView Release Packaging Script v1.0%NC%
echo %GREEN%============================================================================%NC%
echo.

REM --- Step 1: Verify Qt installation ---
echo %YELLOW%[1/6]%NC% Verifying Qt installation...
if not exist "%QT_PATH%\bin\windeployqt.exe" (
    echo %RED%ERROR: Qt not found at %QT_PATH%%NC%
    echo Please edit this script and set QT_PATH to your Qt installation.
    exit /b 1
)
echo       Qt found at %QT_PATH%

REM --- Step 2: Clean previous builds ---
echo %YELLOW%[2/6]%NC% Cleaning previous builds...
if exist "%BUILD_DIR%" (
    rmdir /s /q "%BUILD_DIR%"
)
mkdir "%BUILD_DIR%"

if exist "%RELEASE_DIR%" (
    rmdir /s /q "%RELEASE_DIR%"
)
mkdir "%RELEASE_DIR%\%PROJECT_NAME%"
echo       Clean complete.

REM --- Step 3: Configure CMake ---
echo %YELLOW%[3/6]%NC% Configuring CMake (Release mode)...
cd "%BUILD_DIR%"
cmake -G "MinGW Makefiles" -DCMAKE_PREFIX_PATH="%QT_PATH%" -DCMAKE_BUILD_TYPE=Release ..
if errorlevel 1 (
    echo %RED%ERROR: CMake configuration failed%NC%
    cd ..
    exit /b 1
)
echo       Configuration complete.

REM --- Step 4: Build ---
echo %YELLOW%[4/6]%NC% Building %PROJECT_NAME%...
mingw32-make -j4
if errorlevel 1 (
    echo %RED%ERROR: Build failed%NC%
    cd ..
    exit /b 1
)
echo       Build complete.

REM --- Step 5: Deploy Qt dependencies ---
echo %YELLOW%[5/6]%NC% Deploying Qt dependencies...
cd ..
copy "%BUILD_DIR%\%PROJECT_NAME%.exe" "%RELEASE_DIR%\%PROJECT_NAME%\"

REM Run windeployqt to copy all required DLLs
"%QT_PATH%\bin\windeployqt.exe" --release --qmldir src\ui "%RELEASE_DIR%\%PROJECT_NAME%\%PROJECT_NAME%.exe"
if errorlevel 1 (
    echo %RED%ERROR: windeployqt failed%NC%
    exit /b 1
)
echo       Dependencies deployed.

REM --- Step 6: Create ZIP archive ---
echo %YELLOW%[6/6]%NC% Creating distribution archive...
cd "%RELEASE_DIR%"

REM Use PowerShell for zipping (available on Windows 10+)
powershell -Command "Compress-Archive -Path '%PROJECT_NAME%' -DestinationPath '%OUTPUT_ZIP%' -Force"
if errorlevel 1 (
    echo %RED%ERROR: Failed to create ZIP archive%NC%
    cd ..
    exit /b 1
)
cd ..
echo       Archive created: %RELEASE_DIR%\%OUTPUT_ZIP%

REM --- Summary ---
echo.
echo %GREEN%============================================================================%NC%
echo %GREEN%  BUILD SUCCESSFUL!%NC%
echo %GREEN%============================================================================%NC%
echo.
echo   Output files:
echo     - Executable: %RELEASE_DIR%\%PROJECT_NAME%\%PROJECT_NAME%.exe
echo     - Archive:    %RELEASE_DIR%\%OUTPUT_ZIP%
echo.
echo   The archive contains all dependencies and can be distributed to
echo   any Windows 10/11 PC without requiring Qt installation.
echo.

endlocal
exit /b 0
