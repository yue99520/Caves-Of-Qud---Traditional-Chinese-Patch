@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

REM ============================================================
REM  install-font-mod.bat
REM  把 fonts\mod\CoQZhTwFont 部署到 CoQ 的 Mods 資料夾。
REM  v0.2 字體方案：以 C# mod 動態注入 Noto Sans TC 為 TMP fallback，
REM  避開 v0.1 直接覆蓋 sharedassets0.assets 造成的版本不相容崩潰。
REM ============================================================

set "PATCH_ROOT=%~dp0"
for %%I in ("%PATCH_ROOT%.") do set "PATCH_ROOT=%%~fI"

set "MOD_NAME=CoQZhTwFont"
set "MOD_SRC=%PATCH_ROOT%\fonts\mod\%MOD_NAME%"
set "MOD_DST=%USERPROFILE%\AppData\LocalLow\Freehold Games\CavesOfQud\Mods\%MOD_NAME%"

echo.
echo ===========================================================
echo   安裝繁中字體 Mod（CoQZhTwFont）
echo ===========================================================
echo   來源：%MOD_SRC%
echo   目的：%MOD_DST%
echo ===========================================================
echo.

if not exist "%MOD_SRC%" (
    echo [錯誤] mod 來源不存在。檢查 fonts\mod\%MOD_NAME%\
    pause
    exit /b 1
)

REM ---- 1. 確保字體 OTF 已下載 ----
if not exist "%MOD_SRC%\NotoSansTC-Regular.otf" (
    echo [提示] 字體 OTF 尚未下載，自動執行 tools\download-noto-tc.bat
    call "%PATCH_ROOT%\tools\download-noto-tc.bat"
    if not exist "%MOD_SRC%\NotoSansTC-Regular.otf" (
        echo [錯誤] 字體下載失敗，請手動執行 tools\download-noto-tc.bat
        pause
        exit /b 1
    )
)

REM ---- 2. 確保 CoQ Mods 父資料夾存在 ----
set "MODS_PARENT=%USERPROFILE%\AppData\LocalLow\Freehold Games\CavesOfQud\Mods"
if not exist "%MODS_PARENT%" (
    echo [提示] CoQ Mods 資料夾不存在，建立中：%MODS_PARENT%
    mkdir "%MODS_PARENT%" >nul 2>nul
)

REM ---- 3. 部署 mod 資料夾 ----
if exist "%MOD_DST%" (
    echo [提示] mod 已存在，將覆蓋更新
)

xcopy /Y /I /E "%MOD_SRC%" "%MOD_DST%" >nul
if errorlevel 1 (
    echo [錯誤] 部署失敗
    pause
    exit /b 1
)

REM ---- 4. 列出部署檔案 ----
echo.
echo [部署完成] 已部署檔案：
dir /B "%MOD_DST%"
echo.

REM ---- 5. 後續指引 ----
echo ===========================================================
echo   下一步（重要！）
echo ===========================================================
echo   1. 啟動 Caves of Qud
echo   2. 主選單選 Settings -^> Modding 分類
echo   3. 啟用「Enable mods」（會要求重啟）
echo   4. 重啟後再回 Settings -^> Modding，啟用「Allow scripting mods」
echo   5. 遊戲會跳出 mod 列表確認框，核准 CoQZhTwFont
echo   6. 重啟遊戲；中文應該不再顯示為方塊
echo.
echo   若仍顯示方塊：
echo     - 開 %%APPDATA%%\..\LocalLow\Freehold Games\CavesOfQud\Player.log
echo     - 搜尋 [CoQZhTwFont] 看訊息（成功/錯誤）
echo     - 把訊息回報給開發者
echo ===========================================================
echo.
pause
exit /b 0
