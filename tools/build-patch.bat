@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  build-patch.bat
REM  把 source\zh-TW\*.xml 與 *.json 同步到
REM  patch\CoQ_Data\StreamingAssets\Base\，並重建 manifest 文字部分
REM ============================================================

set "PATCH_ROOT=%~dp0..\"
for %%I in ("%PATCH_ROOT%.") do set "PATCH_ROOT=%%~fI"

set "SRC=%PATCH_ROOT%\source\zh-TW"
set "DST=%PATCH_ROOT%\patch\CoQ_Data\StreamingAssets\Base"

if not exist "%SRC%" (
    echo [錯誤] 找不到 source\zh-TW
    pause
    exit /b 1
)

echo.
echo ===========================================================
echo   建構補丁文字檔
echo ===========================================================
echo   來源：%SRC%
echo   目的：%DST%
echo ===========================================================
echo.

if not exist "%DST%" mkdir "%DST%"

REM 同步 .xml 與 .json
robocopy "%SRC%" "%DST%" *.xml *.json /E /NFL /NDL /NJH /NJS /NC /NS >nul
if errorlevel 8 (
    echo [錯誤] robocopy 失敗
    exit /b 1
)

echo.
echo [完成] 翻譯檔已部署到 patch\CoQ_Data\StreamingAssets\Base\
echo.
echo 提示：
echo   - manifest.txt 為手動維護，新增/刪除翻譯檔後請編輯該檔
echo   - 完成後執行 install.bat 部署到遊戲
echo.
pause
exit /b 0
