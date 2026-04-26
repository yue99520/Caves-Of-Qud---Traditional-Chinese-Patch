@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  uninstall-font-mod.bat
REM  從 CoQ 的 Mods 資料夾移除 CoQZhTwFont
REM ============================================================

set "MOD_NAME=CoQZhTwFont"
set "MOD_DST=%USERPROFILE%\AppData\LocalLow\Freehold Games\CavesOfQud\Mods\%MOD_NAME%"

echo.
echo ===========================================================
echo   卸載繁中字體 Mod（CoQZhTwFont）
echo ===========================================================
echo   目的：%MOD_DST%
echo ===========================================================
echo.

if not exist "%MOD_DST%" (
    echo [提示] mod 未安裝，無需卸載。
    pause
    exit /b 0
)

rmdir /S /Q "%MOD_DST%"
if errorlevel 1 (
    echo [錯誤] 移除失敗。請確認遊戲已關閉，或手動刪除：
    echo     %MOD_DST%
    pause
    exit /b 1
)

echo [完成] 已移除 mod。
echo.
echo 若要徹底還原，記得在遊戲 Settings -^> Modding 也停用「Enable mods」。
echo.
pause
exit /b 0
