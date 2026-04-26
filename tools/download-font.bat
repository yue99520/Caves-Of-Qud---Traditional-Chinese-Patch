@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  Caves of Qud 繁體中文化補丁 - download-font.bat
REM  從 lofucc/caves-of-qud-chinese 下載含 CJK TMP 字體的
REM  sharedassets0.assets 至 fonts\built\
REM
REM  字體：Noto Sans CJK Regular（Google，SIL OFL 1.1）
REM  上游：https://github.com/lofucc/caves-of-qud-chinese
REM  授權：上游無明確 LICENSE，本補丁不重新發佈，僅由本腳本
REM        在使用者本機自動下載。
REM ============================================================

set "PATCH_ROOT=%~dp0..\"
for %%I in ("%PATCH_ROOT%.") do set "PATCH_ROOT=%%~fI"

set "FONT_URL=https://raw.githubusercontent.com/lofucc/caves-of-qud-chinese/main/sharedassets0.assets"
set "FONT_DIR=%PATCH_ROOT%\fonts\built"
set "FONT_FILE=%FONT_DIR%\sharedassets0.assets"
set "EXPECTED_SIZE=59347916"

if not exist "%FONT_DIR%" mkdir "%FONT_DIR%"

if exist "%FONT_FILE%" (
    for %%S in ("%FONT_FILE%") do set "cur=%%~zS"
    if "!cur!"=="%EXPECTED_SIZE%" (
        echo [跳過] 字體檔已存在且尺寸正確：%FONT_FILE%
        goto :done
    )
    echo [提示] 已存在的字體檔尺寸不符 ^(目前=!cur! / 預期=%EXPECTED_SIZE%^)，重新下載
    del /Q "%FONT_FILE%"
)

echo.
echo ===========================================================
echo   下載字體資源
echo ===========================================================
echo   來源：%FONT_URL%
echo   目的：%FONT_FILE%
echo   大小：%EXPECTED_SIZE% bytes ^(約 57 MB^)
echo ===========================================================
echo.
echo 致謝：CJK 字體來自 lofucc/caves-of-qud-chinese 社區成果
echo       字體本體 Noto Sans CJK 為 Google 釋出，SIL OFL 1.1 授權
echo.

where curl.exe >nul 2>nul
if errorlevel 1 (
    echo [錯誤] 找不到 curl.exe。Windows 10 1803+ 內建，請更新系統。
    exit /b 1
)

curl.exe -L --fail --output "%FONT_FILE%" "%FONT_URL%"
if errorlevel 1 (
    echo.
    echo [錯誤] 下載失敗。
    if exist "%FONT_FILE%" del /Q "%FONT_FILE%"
    exit /b 1
)

REM 校驗大小
for %%S in ("%FONT_FILE%") do set "got=%%~zS"
if not "!got!"=="%EXPECTED_SIZE%" (
    echo.
    echo [錯誤] 下載完成但尺寸不符 ^(實際=!got! / 預期=%EXPECTED_SIZE%^)
    echo 可能上游檔案已更新，請開啟 issue 回報。
    del /Q "%FONT_FILE%"
    exit /b 1
)

echo.
echo [完成] 字體下載成功：%FONT_FILE%

:done
exit /b 0
