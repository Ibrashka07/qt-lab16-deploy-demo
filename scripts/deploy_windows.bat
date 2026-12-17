@echo off
setlocal
cd /d "%~dp0.." || goto :error
if exist env.bat call env.bat
set "BUILD_DIR=build\release"
set "DIST_DIR=dist\windows"
if exist "%DIST_DIR%" (
    echo Output already exists: %DIST_DIR%. Move it before redeploying.
    exit /b 1
)
if not exist "%BUILD_DIR%\DeployDemo.exe" goto :error
findstr /i /r /c:"^CMAKE_BUILD_TYPE:.*=Release$" "%BUILD_DIR%\CMakeCache.txt" >nul || goto :error
mkdir "%DIST_DIR%" || goto :error
copy /y "%BUILD_DIR%\DeployDemo.exe" "%DIST_DIR%\DeployDemo.exe" >nul || goto :error
windeployqt --release --compiler-runtime --dir "%DIST_DIR%" "%DIST_DIR%\DeployDemo.exe" || goto :error
if not exist "%DIST_DIR%\platforms\qwindows.dll" goto :error
if not exist "%DIST_DIR%\sqldrivers\qsqlite.dll" goto :error
echo Distribution ready: %DIST_DIR%
exit /b 0
:error
echo Deployment failed. Check Qt PATH, build configuration, and output.
exit /b 1
