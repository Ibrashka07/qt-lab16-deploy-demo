@echo off
rem Copy to env.bat, then replace these examples with your own paths.
set "QT_KIT=D:\Qt\6.12.0\mingw_64"
set "QT_COMPILER=D:\Qt\Tools\mingw1310_64\bin"
set "QT_CMAKE=D:\Qt\Tools\CMake_64\bin"
set "QT_NINJA=D:\Qt\Tools\Ninja"
set "PATH=%QT_KIT%\bin;%QT_COMPILER%;%QT_CMAKE%;%QT_NINJA%;%PATH%"
cd /d "%~dp0"
