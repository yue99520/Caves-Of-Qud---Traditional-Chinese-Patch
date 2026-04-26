# Caves of Qud 繁體中文化補丁

獨立可裝可卸的《Caves of Qud》（庫德洞窟）繁體中文化補丁。

**版本：** v0.2
**目標遊戲版本：** Caves of Qud 1.0 穩定版（Steam）
**作者：** Caves of Qud 繁中社群（藉由 Claude 協作翻譯）

---

## 目前涵蓋

v0.2 翻譯了下列遊戲檔案：

| 檔案 | 內容 | 狀態 |
|---|---|---|
| `Manual.xml` | 遊戲幫助手冊（屬性、戰鬥、技能、突變、藥劑等） | ✅ |
| `Options.xml` | 設定選單（音效、顯示、控制、UI、自動化、提示等） | ✅ |
| `Skills.xml` | 所有技能與能力名稱、描述 | ✅ |
| `Mutations.xml` | 所有突變與缺陷的描述（Name 仍為英文，待 v0.3） | ⚠️ 部分 |
| `Genders.xml` | 性別代名詞與稱謂 | ✅ |
| `PronounSets.xml` | 玩家代名詞集 | ✅ |

**尚未涵蓋（後續版本）：**
- 對話（Conversations.xml）
- 物品/生物名稱（ObjectBlueprints/）
- 派系（Factions.xml）
- 書籍（Books.xml）
- 程序化文本（LibraryCorpus.json）

---

## 安裝（兩步驟）

本補丁分兩部分：
- **文字翻譯** → 覆蓋 Steam 安裝目錄的 XML 檔（`install.bat`）
- **中文字體** → 安裝為 CoQ C# Mod，動態注入 TMP fallback（`install-font-mod.bat`）

兩個都裝才能看到中文。只裝文字會看到方塊「□」。

### 系統需求
- Windows 10（1803+）或 Windows 11
- 已安裝 Caves of Qud（Steam 版）
- 需要網路（自動下載字體 OTF）

### 步驟 1：安裝文字翻譯

1. 打開 `settings.cfg`，確認 `GAME_PATH=` 是你的 CoQ 安裝路徑。預設：
   ```
   GAME_PATH=C:\Program Files (x86)\Steam\steamapps\common\Caves of Qud
   INSTALL_FONT=0
   INSTALL_TEXT=1
   ```
   若你的安裝路徑不同，請手動修改 `GAME_PATH`（不含結尾反斜線）。

   `INSTALL_FONT=0` 預設為 0：不要再走 v0.1 的字體覆蓋方式（會閃退）。字體改用步驟 2 的 mod 方式處理。

2. 雙擊 `install.bat`。看到「安裝完成」即成功。
3. 啟動遊戲驗證：UI 應為中文，但**字符仍會顯示為方塊「□」**（因為字體還沒裝）。

### 步驟 2：安裝中文字體 Mod

4. 雙擊 `install-font-mod.bat`。腳本會：
   - 自動下載 Noto Sans CJK TC Regular（約 16 MB，首次需要網路）
   - 把 `CoQZhTwFont` mod 部署到 `%USERPROFILE%\AppData\LocalLow\Freehold Games\CavesOfQud\Mods\`

5. **啟動遊戲，第一次需要在遊戲內啟用 mod：**
   - 主選單 → **Settings**（設定） → **Modding** 分類
   - 勾選 **Enable mods**（啟用模組）→ 會要求重啟，按確認
   - 重啟後再進 **Settings → Modding** → 勾選 **Allow scripting mods**（允許腳本模組）
   - 遊戲會跳出 mod 列表確認框，**核准 CoQZhTwFont**
   - 再次重啟遊戲

6. 進入主選單，中文應該不再是方塊。

---

## 卸載

- **文字翻譯：** 雙擊 `uninstall.bat`，從 `backup\` 還原原始 XML
- **字體 Mod：** 雙擊 `uninstall-font-mod.bat`，移除 mod 資料夾

兩個獨立，可分別卸載。

---

## 工具

| 檔案 | 用途 |
|---|---|
| `install.bat` | 安裝文字翻譯（覆蓋 Steam 目錄） |
| `uninstall.bat` | 還原原始檔案 |
| `verify.bat` | 檢查文字翻譯安裝狀態 |
| `install-font-mod.bat` | 安裝字體 Mod 到 CoQ Mods 資料夾 |
| `uninstall-font-mod.bat` | 移除字體 Mod |
| `tools\download-noto-tc.bat` | 手動觸發字體下載 |
| `tools\extract-strings.bat` | 從遊戲拷貝英文原文到 `source\en\`（給譯者用） |
| `tools\build-patch.bat` | 從 `source\zh-TW\` 同步到 `patch\` |
| `tools\diff-update.bat` | 遊戲更新後比對找出變更（給譯者用） |

---

## 字體說明

**v0.1（已棄用）採用「直接覆蓋 sharedassets0.assets」**：
- 從 lofucc/caves-of-qud-chinese 下載並覆蓋
- ❌ 該檔案是從**舊版** CoQ 編出來的，與目前 v1.0 二進位格式不相容
- 結果：遊戲一開即閃退（Unity `CachedReader::OutOfBoundsError`）

**v0.2 改用 C# Mod 動態注入**：
- mod 在遊戲啟動時呼叫 `TMP_FontAsset.CreateFontAsset(...)` 從 OTF 動態建立 TMP 字體
- 加進 `TMP_Settings.fallbackFontAssets` 全域 fallback 鏈
- 原始字體仍為主字體；遇到中文字符自動 fallback 到 Noto Sans TC 動態渲染
- ✅ 不修改任何 Steam 檔案，不會被遊戲版本綁住，不會被 Steam 校驗還原

字體本體：**Noto Sans CJK TC Regular**（Google，SIL OFL 1.1，可自由分發）。

---

## 常見問題

### Q1：Steam 校驗遊戲檔案後文字補丁失效

Steam 會還原修改過的遊戲檔案。重新執行 `install.bat` 即可（`backup\` 仍在）。

字體 mod 不受影響，因為它在 `%APPDATA%` 而非 Steam 目錄。

### Q2：遊戲更新後文字補丁失效

遊戲更新會改寫遊戲目錄。流程：
1. 跑 `tools\diff-update.bat` 比對新舊原文
2. 對變更檔案重新翻譯
3. `tools\build-patch.bat` 重建 patch
4. `install.bat` 部署

### Q3：裝完字體 mod 後中文還是方塊

檢查順序：
1. `Settings → Modding → Enable mods` 是否打勾？
2. `Settings → Modding → Allow scripting mods` 是否打勾？
3. 在 mod 列表中，**CoQZhTwFont** 是否已核准？
4. 開 `%USERPROFILE%\AppData\LocalLow\Freehold Games\CavesOfQud\Player.log`，搜尋 `[CoQZhTwFont]`：
   - 找不到任何相關訊息 → mod 沒有跑，回到上面三點
   - 看到 `Failed to create TMP_FontAsset` 等錯誤 → 把訊息回報
   - 看到 `Noto Sans TC fallback 注入成功` → 表示 mod 成功，但可能字體選擇有問題

### Q4：我想關掉字體 mod 但保留文字翻譯

在遊戲 `Settings → Modding` 取消勾選 CoQZhTwFont 的核准；或執行 `uninstall-font-mod.bat`。文字翻譯不受影響。

### Q5：能不能把字體 mod 改成自動啟用？

不行，CoQ 出於安全考量，每個 C# mod 第一次都要使用者本人在遊戲內核准。沒有命令列方式跳過。

### Q6：我不想用網路下載字體

手動下載 [NotoSansCJKtc-Regular.otf](https://github.com/notofonts/noto-cjk/raw/main/Sans/OTF/TraditionalChinese/NotoSansCJKtc-Regular.otf)（16 MB），改名為 `NotoSansTC-Regular.otf`，放到 `fonts\mod\CoQZhTwFont\` 然後跑 `install-font-mod.bat`。

### Q7：我想自己翻譯更多內容

歡迎！流程：
1. `tools\extract-strings.bat` → 拷英文到 `source\en\`
2. 在 `source\zh-TW\` 建立對應翻譯檔
3. 參考 `source\glossary.tsv`（術語表）和 `source\style-guide.md`（風格指南）
4. 在 `patch\manifest.txt` 加入新翻譯檔的相對路徑
5. `tools\build-patch.bat` 同步到 `patch\`
6. `install.bat` 部署

---

## 翻譯品質

本補丁追求專業翻譯品質：
- 統一術語表（`source/glossary.tsv`，200+ 條）
- 文體風格指南（`source/style-guide.md`）
- 變數標記、顏色標記、特殊字符均完整保留

若發現翻譯錯誤或建議，請於專案頁面回報。

---

## 授權

- **本補丁腳本與翻譯文本：** MIT License（見 `LICENSE`）
- **字體本體（Noto Sans CJK TC）：** SIL Open Font License 1.1（Google 釋出）
- **遊戲本體：** Freehold Games，© 所有權利保留

本補丁不重新發佈遊戲本體；字體 OTF 由本機腳本下載自 Google 官方倉庫。
