@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  extract-strings.bat
REM  將 %GAME_PATH%\CoQ_Data\StreamingAssets\Base 全部複製到
REM  source\en\，作為翻譯來源真相
REM ============================================================

set "PATCH_ROOT=%~dp0..\"
for %%I in ("%PATCH_ROOT%.") do set "PATCH_ROOT=%%~fI"

set "GAME_PATH=C:\Program Files (x86)\Steam\steamapps\common\Caves of Qud"

for /f "usebackq tokens=1,* delims==" %%A in ("%PATCH_ROOT%\settings.cfg") do (
    set "k=%%A"
    set "v=%%B"
    if not "!k!"=="" if not "!k:~0,1!"==";" (
        if /i "!k!"=="GAME_PATH" set "GAME_PATH=!v!"
    )
)

set "SRC=%GAME_PATH%\CoQ_Data\StreamingAssets\Base"
set "DST=%PATCH_ROOT%\source\en"

if not exist "%SRC%" (
    echo [錯誤] 找不到遊戲文字目錄：%SRC%
    pause
    exit /b 1
)

echo.
echo ===========================================================
echo   提取英文原文
echo ===========================================================
echo   來源：%SRC%
echo   目的：%DST%
echo ===========================================================
echo.

if not exist "%DST%" mkdir "%DST%"

REM 只拷貝 .xml 與 .json，避免抓到地圖 .rpm 與貼圖 .png
xcopy /Y /I /E "%SRC%\*.xml" "%DST%\" >nul
xcopy /Y /I /E "%SRC%\*.json" "%DST%\" >nul

REM 子目錄 ObjectBlueprints 也要
if exist "%SRC%\ObjectBlueprints" (
    xcopy /Y /I /E "%SRC%\ObjectBlueprints\*.xml" "%DST%\ObjectBlueprints\" >nul
)

echo.
echo [完成] 英文原文已提取到 source\en\
dir /B /S "%DST%\*.xml" "%DST%\*.json" 2>nul | find /C /V ""
echo 個檔案
echo.
pause
exit /b 0
