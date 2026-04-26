@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  download-noto-tc.bat
REM  下載 Noto Sans CJK TC（繁體）字體 OTF 檔到 fonts\mod\CoQZhTwFont\
REM
REM  字體：Noto Sans CJK TC Regular（Google，SIL OFL 1.1）
REM  上游：https://github.com/notofonts/noto-cjk
REM  大小：約 16 MB
REM ============================================================

set "PATCH_ROOT=%~dp0..\"
for %%I in ("%PATCH_ROOT%.") do set "PATCH_ROOT=%%~fI"

set "FONT_URL=https://raw.githubusercontent.com/notofonts/noto-cjk/main/Sans/OTF/TraditionalChinese/NotoSansCJKtc-Regular.otf"
set "FONT_DIR=%PATCH_ROOT%\fonts\mod\CoQZhTwFont"
set "FONT_FILE=%FONT_DIR%\NotoSansTC-Regular.otf"
set "EXPECTED_SIZE=16435884"

if not exist "%FONT_DIR%" mkdir "%FONT_DIR%"

if exist "%FONT_FILE%" (
    for %%S in ("%FONT_FILE%") do set "cur=%%~zS"
    if "!cur!"=="%EXPECTED_SIZE%" (
        echo [跳過] 字體已存在且尺寸正確：%FONT_FILE%
        goto :done
    )
    echo [提示] 已存在但尺寸不符（!cur!），重新下載
    del /Q "%FONT_FILE%"
)

echo.
echo ===========================================================
echo   下載 Noto Sans CJK TC（繁體）字體
echo ===========================================================
echo   來源：%FONT_URL%
echo   目的：%FONT_FILE%
echo   大小：約 16 MB
echo ===========================================================
echo.
echo 致謝：Noto Sans CJK 由 Google 釋出，SIL OFL 1.1 授權
echo.

where curl.exe >nul 2>nul
if errorlevel 1 (
    echo [錯誤] 找不到 curl.exe（Windows 10 1803+ 內建）。
    exit /b 1
)

curl.exe -L --fail --output "%FONT_FILE%" "%FONT_URL%"
if errorlevel 1 (
    echo [錯誤] 下載失敗。
    if exist "%FONT_FILE%" del /Q "%FONT_FILE%"
    exit /b 1
)

REM 校驗大小
for %%S in ("%FONT_FILE%") do set "got=%%~zS"
if not "!got!"=="%EXPECTED_SIZE%" (
    echo [警告] 下載完成但尺寸不符（!got! vs %EXPECTED_SIZE%）。
    echo 可能上游有更新。如果遊戲能正常顯示中文，可忽略此警告。
)

echo.
echo [完成] 字體已下載：%FONT_FILE%

:done
exit /b 0
