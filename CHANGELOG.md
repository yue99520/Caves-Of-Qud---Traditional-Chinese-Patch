# 更新紀錄

格式：[版本] - 日期；型別 = Added/Changed/Fixed/Removed

## [v0.4] - 2026-04-26

### Added
- **Genotypes.xml** 完整翻譯：True Kin / Mutated Human DisplayName 與屬性描述、`<extrainfo>` bullet
- **Factions.xml** 翻譯：65 個派系 DisplayName + Description / DefaultAddress / RecipeText
- **ObjectBlueprints/Items.xml** 部分翻譯：199 個常用物品（武器、護甲、工具、廢料），其餘 ~630 個待後續處理
- **ObjectBlueprints/Foods.xml** 完整翻譯：134 種食物（包含 mazebeard/stillbeard 等鬚腺類、肉乾、發酵物等）

### Fixed
- **EmbarkModules.xml v0.3 critical bug**：`<name>...</name>` 元素還原為英文（是 module lookup key，翻譯了會 NullReferenceException at handleBootEvent）
- 4 個 pregen 的 `<code>` base64 區塊修正（v0.3 部署時人工複製錯位）

### Added Tools
- `tools/verify-translation.py` 升級：加入 `<name>` 元素一致性檢查
- `tools/items_translations.py` Items 翻譯字典模組
- `tools/foods_translations.py` Foods 翻譯字典模組

## [v0.3.1] - 2026-04-26

### Fixed
- 同 v0.4 EmbarkModules `<name>` 修正

## [v0.3] - 2026-04-26

### Added
- EmbarkModules.xml + Quests.xml 翻譯
- ⚠️ v0.3 有 EmbarkModules `<name>` bug 與 base64 錯位 bug，已於 v0.3.1/v0.4 修正

## [v0.2] - 2026-04-26

### Added
- **C# Mod 字體方案：`CoQZhTwFont`** — 動態注入 Noto Sans CJK TC 為 TMP 全域 fallback
  - mod 資料夾：`fonts/mod/CoQZhTwFont/`（manifest.json + FontFallback.cs）
  - 觸發：`[XRL.HasModSensitiveStaticCache]` + `[XRL.ModSensitiveCacheInit]`，並有靜態建構子雙保險
  - 三層字體載入策略：(1) `TMP_FontAsset.CreateFontAsset(string)` (2) 完整參數版 (3) `Font.CreateDynamicFontFromOSFont`
  - 失敗時詳盡記錄到 Unity Player.log（`[CoQZhTwFont]` 前綴）
- `install-font-mod.bat` / `uninstall-font-mod.bat` — 部署/移除 mod 到 CoQ Mods 資料夾
- `tools/download-noto-tc.bat` — 自動下載 Noto Sans CJK TC Regular（16 MB）
- README 重寫：兩步驟安裝流程（文字 + 字體 mod 分別處理）

### Changed
- `settings.cfg` 預設 `INSTALL_FONT=0`，install.bat 不再覆蓋 `sharedassets0.assets`

### Removed
- 移除 `fonts/built/sharedassets0.assets`（v0.1 從 lofucc 下載的字體檔，與 v1.0 不相容）
- `tools/download-font.bat` 保留但不再被 install.bat 自動呼叫

## [v0.1.1] - 2026-04-26

### Fixed
- **重大：v0.1 安裝後啟動遊戲立即閃退**
  - 根因：lofucc/caves-of-qud-chinese 的 `sharedassets0.assets` 是從**舊版** CoQ 編出來的，與目前 v1.0 穩定版二進位格式不相容
  - Unity log 表現：`CachedReader::OutOfBoundsError` → `SerializedFile::ReadObject` → `LoadSceneOperation::Perform`
  - 修復：`settings.cfg` 預設 `INSTALL_FONT=0`，跳過字體覆蓋。文字翻譯仍可運作（字符會顯示為 □）。

## [v0.1] - 2026-04-26

### Added
- 補丁骨架建立：`install.bat` / `uninstall.bat` / `verify.bat`、`settings.cfg`、`patch/manifest.txt`
- 翻譯工作流工具：`tools/extract-strings.bat`、`tools/build-patch.bat`、`tools/diff-update.bat`、`tools/download-font.bat`
- 翻譯規範：`source/glossary.tsv`（200+ 術語）與 `source/style-guide.md`
- 6 個起步檔案的繁中翻譯：
  - `Manual.xml` — 遊戲幫助手冊（屬性、戰鬥、技能、突變、藥劑等）
  - `Options.xml` — 設定選單
  - `Skills.xml` — 所有技能與能力（Name + Description）
  - `Mutations.xml` — 所有突變與缺陷（DisplayName + BearerDescription + 描述塊；Name 維持英文）
  - `Genders.xml` — 性別代名詞與稱謂
  - `PronounSets.xml` — 玩家代名詞集
- 字體支援：`tools/download-font.bat` 自動從 lofucc/caves-of-qud-chinese 下載 sharedassets0.assets ⚠️ 經測試與 v1.0 不相容，已於 v0.1.1 停用

### Known Limitations
- ⚠️ Mutations.xml 的 Name 屬性維持英文（避免與 Creatures.xml 等檔案交叉引用衝突），v0.3 統一處理
- ⚠️ Options.xml 的 Category 屬性維持英文（避免遊戲程式碼可能的字串檢查），分類標籤會顯示為英文
- ⚠️ 對話（Conversations.xml）、物品/生物（ObjectBlueprints/）、書籍（Books.xml）、派系（Factions.xml）、程序化文本（LibraryCorpus.json）尚未翻譯

### Roadmap
- v0.3：翻譯 ObjectBlueprints/Items.xml、Creatures.xml、Foods.xml；統一突變 Name
- v0.4：翻譯 Factions.xml、Books.xml、Conversations.xml（最大塊，分批）
- v0.5：翻譯 LibraryCorpus.json
- v0.6：QA 校稿、術語表回灌一致化
