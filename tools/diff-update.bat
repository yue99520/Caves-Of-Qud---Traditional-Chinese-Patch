@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  diff-update.bat
REM  遊戲更新後，比對 source\en（舊版本）和遊戲新版本
REM  用 fc 找出新增/變更的檔案，提示哪些需要重新翻譯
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

set "OLD=%PATCH_ROOT%\source\en"
set "NEW=%GAME_PATH%\CoQ_Data\StreamingAssets\Base"

if not exist "%OLD%" (
    echo [錯誤] source\en 不存在，先執行 extract-strings.bat
    pause
    exit /b 1
)

echo.
echo ===========================================================
echo   比對遊戲更新
echo ===========================================================
echo   舊版（source\en）vs 新版（遊戲目錄）
echo ===========================================================
echo.

set /a same=0
set /a changed=0
set /a added=0

REM 檢查每個既有檔案是否變更
for /r "%OLD%" %%F in (*.xml *.json) do (
    set "abs=%%F"
    set "rel=!abs:%OLD%\=!"
    set "newfile=%NEW%\!rel!"
    if exist "!newfile!" (
        fc /b "%%F" "!newfile!" >nul 2>nul
        if errorlevel 1 (
            echo [變更] !rel!
            set /a changed+=1
        ) else (
            set /a same+=1
        )
    ) else (
        echo [刪除] !rel!  ^(新版已不存在^)
        set /a changed+=1
    )
)

REM 檢查新版有但舊版沒有的
for /r "%NEW%" %%F in (*.xml *.json) do (
    set "abs=%%F"
    set "rel=!abs:%NEW%\=!"
    set "oldfile=%OLD%\!rel!"
    if not exist "!oldfile!" (
        echo [新增] !rel!
        set /a added+=1
    )
)

echo.
echo ===========================================================
echo   摘要
echo     未變更：!same!  已變更：!changed!  新增：!added!
echo.
echo   建議：
echo     1. 變更/新增檔案需要重新或新翻譯
echo     2. 確認後執行 extract-strings.bat 更新 source\en
echo     3. 對 source\zh-TW 中對應檔案做 patch
echo ===========================================================
echo.
pause
exit /b 0
