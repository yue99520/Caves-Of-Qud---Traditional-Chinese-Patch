@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul

REM ============================================================
REM  Caves of Qud 繁體中文化補丁 - install.bat
REM ============================================================

set "PATCH_ROOT=%~dp0"
for %%I in ("%PATCH_ROOT%.") do set "PATCH_ROOT=%%~fI"

REM ---- 預設值 ----
set "GAME_PATH=C:\Program Files (x86)\Steam\steamapps\common\Caves of Qud"
set "INSTALL_FONT=1"
set "INSTALL_TEXT=1"
set "FONT_SOURCE=lofucc"

REM ---- 讀取 settings.cfg（呼叫子程序避免 for /f 嵌套陷阱）----
if not exist "%PATCH_ROOT%\settings.cfg" (
    echo [錯誤] 找不到 settings.cfg
    pause
    exit /b 1
)
call :load_settings

REM ---- 驗證遊戲路徑 ----
if not exist "!GAME_PATH!\CoQ.exe" (
    echo [錯誤] 找不到遊戲執行檔：
    echo     "!GAME_PATH!\CoQ.exe"
    echo 請編輯 settings.cfg 修改 GAME_PATH 後重試。
    pause
    exit /b 1
)

echo.
echo ===========================================================
echo   Caves of Qud 繁體中文化補丁 - 安裝
echo ===========================================================
echo   遊戲路徑：!GAME_PATH!
echo   安裝文字：!INSTALL_TEXT!
echo   安裝字體：!INSTALL_FONT!  ^(來源：!FONT_SOURCE!^)
echo ===========================================================
echo.

REM ---- 字體：必要時自動下載 ----
if "!INSTALL_FONT!"=="1" (
    if not exist "!PATCH_ROOT!\fonts\built\sharedassets0.assets" (
        echo [提示] 尚未下載字體資源，呼叫 download-font.bat...
        call "!PATCH_ROOT!\tools\download-font.bat"
    )
    if not exist "!PATCH_ROOT!\fonts\built\sharedassets0.assets" (
        echo [錯誤] 字體下載失敗。請手動執行 tools\download-font.bat 或將 INSTALL_FONT 設為 0。
        pause
        exit /b 1
    )
    REM 同步到 patch\ 樹
    if not exist "!PATCH_ROOT!\patch\CoQ_Data" mkdir "!PATCH_ROOT!\patch\CoQ_Data"
    copy /Y "!PATCH_ROOT!\fonts\built\sharedassets0.assets" "!PATCH_ROOT!\patch\CoQ_Data\sharedassets0.assets" >nul
)

REM ---- 解析 manifest 並逐檔部署 ----
set /a count=0
set /a backed=0
set /a skipped=0

for /f "usebackq delims=" %%L in ("!PATCH_ROOT!\patch\manifest.txt") do call :process_line "%%L"

REM ---- 寫 install_state ----
> "!PATCH_ROOT!\backup\install_state.txt" (
    echo Caves of Qud 繁體中文化補丁
    echo Installed: %DATE% %TIME%
    echo GamePath:  !GAME_PATH!
    echo Files:     !count!
    echo BackedUp:  !backed!
    echo Skipped:   !skipped!
)

echo.
echo ===========================================================
echo   安裝完成
echo     部署檔案：!count! 個
echo     新建備份：!backed! 個
echo     略過：    !skipped! 個
echo.
echo   執行 verify.bat 檢查狀態，或啟動遊戲驗證效果。
echo ===========================================================
echo.
pause
exit /b 0


REM ============================================================
REM  Subroutines
REM ============================================================

:load_settings
    for /f "usebackq tokens=1,* delims==" %%A in ("!PATCH_ROOT!\settings.cfg") do (
        if not "%%~A"=="" call :apply_setting "%%~A" "%%~B"
    )
    goto :eof

:apply_setting
    set "k=%~1"
    set "v=%~2"
    REM 跳過註解（首字元為分號）
    if "!k:~0,1!"==";" goto :eof
    if /i "!k!"=="GAME_PATH"    set "GAME_PATH=!v!"
    if /i "!k!"=="INSTALL_FONT" set "INSTALL_FONT=!v!"
    if /i "!k!"=="INSTALL_TEXT" set "INSTALL_TEXT=!v!"
    if /i "!k!"=="FONT_SOURCE"  set "FONT_SOURCE=!v!"
    goto :eof

:process_line
    set "line=%~1"
    if "!line!"=="" goto :eof
    if "!line:~0,1!"==";" goto :eof
    set "rel=!line!"
    REM 判斷是字體行還是文字行
    echo !rel! | findstr /i "sharedassets0\.assets" >nul
    if errorlevel 1 (
        REM 文字行
        if "!INSTALL_TEXT!"=="1" (
            call :deploy "!rel!"
        ) else (
            set /a skipped+=1
        )
    ) else (
        REM 字體行
        if "!INSTALL_FONT!"=="1" (
            call :deploy "!rel!"
        ) else (
            set /a skipped+=1
        )
    )
    goto :eof

:deploy
    set "rel=%~1"
    set "src=!PATCH_ROOT!\patch\!rel!"
    set "dst=!GAME_PATH!\!rel!"
    set "bak=!PATCH_ROOT!\backup\!rel!"

    if not exist "!src!" (
        echo [略過] 補丁未提供：!rel!
        set /a skipped+=1
        goto :eof
    )

    REM 備份原檔（若尚未備份且原檔存在）
    if not exist "!bak!" (
        if exist "!dst!" (
            for %%F in ("!bak!") do if not exist "%%~dpF" mkdir "%%~dpF" >nul 2>nul
            copy /Y "!dst!" "!bak!" >nul
            if not errorlevel 1 set /a backed+=1
        )
    )

    REM 確保目的目錄存在
    for %%F in ("!dst!") do if not exist "%%~dpF" mkdir "%%~dpF" >nul 2>nul

    REM 部署
    copy /Y "!src!" "!dst!" >nul
    if errorlevel 1 (
        echo [失敗] !rel!
    ) else (
        echo [部署] !rel!
        set /a count+=1
    )
    goto :eof
