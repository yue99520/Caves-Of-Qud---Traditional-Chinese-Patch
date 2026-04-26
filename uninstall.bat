@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  Caves of Qud 繁體中文化補丁 - uninstall.bat
REM  從 backup\ 還原所有原始檔案到遊戲目錄
REM  保留 backup\ 內容（給 Steam 校驗後可重新 install 用）
REM ============================================================

set "PATCH_ROOT=%~dp0"
for %%I in ("%PATCH_ROOT%.") do set "PATCH_ROOT=%%~fI"

set "GAME_PATH=C:\Program Files (x86)\Steam\steamapps\common\Caves of Qud"

if not exist "%PATCH_ROOT%\settings.cfg" (
    echo [錯誤] 找不到 settings.cfg
    pause
    exit /b 1
)

for /f "usebackq tokens=1,* delims==" %%A in ("%PATCH_ROOT%\settings.cfg") do (
    set "k=%%A"
    set "v=%%B"
    if not "!k!"=="" if not "!k:~0,1!"==";" (
        if /i "!k!"=="GAME_PATH" set "GAME_PATH=!v!"
    )
)

if not exist "%GAME_PATH%\CoQ.exe" (
    echo [錯誤] 找不到遊戲執行檔：
    echo     "%GAME_PATH%\CoQ.exe"
    pause
    exit /b 1
)

if not exist "%PATCH_ROOT%\backup\install_state.txt" (
    echo [警告] 找不到 backup\install_state.txt，補丁可能未安裝。
    echo 仍要嘗試從 backup\ 還原嗎？^(Y/N^)
    set /p ans=
    if /i not "!ans!"=="Y" (
        echo 已取消。
        pause
        exit /b 0
    )
)

echo.
echo ===========================================================
echo   Caves of Qud 繁體中文化補丁 - 卸載
echo ===========================================================
echo   遊戲路徑：%GAME_PATH%
echo   還原來源：%PATCH_ROOT%\backup
echo ===========================================================
echo.

set /a restored=0
set /a missing=0

REM 遍歷 backup\ 樹，把每個檔案還原到遊戲目錄對應位置
pushd "%PATCH_ROOT%\backup" >nul
for /r %%F in (*.*) do (
    set "abs=%%F"
    set "rel=!abs:%PATCH_ROOT%\backup\=!"
    REM 跳過 install_state.txt 與 .keep
    if /i not "!rel!"=="install_state.txt" if /i not "!rel!"==".keep" (
        set "dst=%GAME_PATH%\!rel!"
        for %%G in ("!dst!") do if not exist "%%~dpG" mkdir "%%~dpG" >nul 2>nul
        copy /Y "!abs!" "!dst!" >nul
        if errorlevel 1 (
            echo [失敗] !rel!
            set /a missing+=1
        ) else (
            echo [還原] !rel!
            set /a restored+=1
        )
    )
)
popd >nul

REM 標記為「未安裝」狀態（移除 install_state.txt 但保留備份檔）
if exist "%PATCH_ROOT%\backup\install_state.txt" del "%PATCH_ROOT%\backup\install_state.txt"

echo.
echo ===========================================================
echo   卸載完成
echo     還原檔案：!restored! 個
echo     失敗：    !missing! 個
echo.
echo   備份檔保留於 backup\，可隨時再次執行 install.bat。
echo   完整移除補丁：直接刪除整個資料夾即可。
echo ===========================================================
echo.
pause
exit /b 0
