@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  Caves of Qud 繁體中文化補丁 - verify.bat
REM  比對遊戲目錄當前檔案 vs 補丁檔案，列出狀態
REM ============================================================

set "PATCH_ROOT=%~dp0"
for %%I in ("%PATCH_ROOT%.") do set "PATCH_ROOT=%%~fI"

set "GAME_PATH=C:\Program Files (x86)\Steam\steamapps\common\Caves of Qud"

for /f "usebackq tokens=1,* delims==" %%A in ("%PATCH_ROOT%\settings.cfg") do (
    set "k=%%A"
    set "v=%%B"
    if not "!k!"=="" if not "!k:~0,1!"==";" (
        if /i "!k!"=="GAME_PATH" set "GAME_PATH=!v!"
    )
)

echo.
echo ===========================================================
echo   Caves of Qud 繁體中文化補丁 - 狀態檢查
echo ===========================================================
echo   遊戲路徑：%GAME_PATH%
echo ===========================================================
echo.

if exist "%PATCH_ROOT%\backup\install_state.txt" (
    echo [狀態] 已標記為已安裝。安裝資訊：
    type "%PATCH_ROOT%\backup\install_state.txt"
) else (
    echo [狀態] 未安裝（或已卸載）。
)
echo.
echo -----------------------------------------------------------
echo  manifest 檔案逐項檢查
echo -----------------------------------------------------------

set /a installed=0
set /a different=0
set /a missing=0
set /a unbacked=0

for /f "usebackq delims=" %%L in ("%PATCH_ROOT%\patch\manifest.txt") do (
    set "line=%%L"
    if not "!line!"=="" if not "!line:~0,1!"==";" (
        set "rel=!line!"
        set "src=%PATCH_ROOT%\patch\!rel!"
        set "dst=%GAME_PATH%\!rel!"
        set "bak=%PATCH_ROOT%\backup\!rel!"

        if not exist "!src!" (
            echo [補丁缺]   !rel!
            set /a missing+=1
        ) else if not exist "!dst!" (
            echo [遊戲缺]   !rel!
            set /a missing+=1
        ) else (
            REM 用檔案大小快速比對（精確 byte 比可選用 fc）
            for %%S in ("!src!") do set "ssize=%%~zS"
            for %%D in ("!dst!") do set "dsize=%%~zD"
            if "!ssize!"=="!dsize!" (
                echo [已安裝]   !rel!
                set /a installed+=1
            ) else (
                echo [大小異]   !rel!  ^(補丁=!ssize! / 遊戲=!dsize!^)
                set /a different+=1
            )
            if not exist "!bak!" set /a unbacked+=1
        )
    )
)

echo.
echo ===========================================================
echo   摘要
echo     已安裝：!installed!  尺寸異常：!different!  缺失：!missing!
echo     未備份：!unbacked!  ^(這些檔將無法 uninstall 還原^)
echo ===========================================================
echo.
pause
exit /b 0
