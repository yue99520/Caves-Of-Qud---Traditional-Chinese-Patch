# 字體處理

本補丁的中文顯示需要替換 `CoQ_Data/sharedassets0.assets` 中的 TextMeshPro 字體資源（內建字體不含 CJK 字形）。

## v0.1 採用方案：借用 lofucc/caves-of-qud-chinese 字體

執行 `install.bat` 時會自動呼叫 `tools/download-font.bat`，從以下位置下載已建好的 `sharedassets0.assets`：

```
https://raw.githubusercontent.com/lofucc/caves-of-qud-chinese/main/sharedassets0.assets
```

該檔案內含 **Noto Sans CJK Regular** 的 TMP_FontAsset（Google 釋出，SIL OFL 1.1 授權）。

### 為什麼借用？

- TMP_FontAsset 必須由 Unity Editor 的 Font Asset Creator 產生，無 CLI 工具
- 本補丁開發環境無 Unity，無法自製
- lofucc 已有可運作的 CJK 字體資源，避免重造輪子
- CJK Unified Ideographs（U+4E00–U+9FFF）平面繁簡共用，繁體 95%+ 字符可正常顯示

### 取捨

- 字形美學偏簡體（Noto CJK SC 變體為主）
- 少數繁體專用字符（如 `麼`、`廠`、`銳`）若不在 SC atlas 內，會顯示為 □
- 可接受作為過渡方案；未來可升級到「真正的繁體版」

### 授權聲明

`sharedassets0.assets` 是 Unity 二進位資源，內含字體 atlas、glyph table、material 等。

- **字體本體**：Google Noto Sans CJK，SIL Open Font License 1.1，可自由分發
- **lofucc 倉庫**：未提供明確 LICENSE 檔，但事實上是公開社區資源
- **本補丁立場**：不重新打包該檔，僅由 `download-font.bat` 在使用者本機自動下載；不屬於本補丁分發內容

如 lofucc 作者要求停止下載引用，本補丁將切換到自製字體方案（見下文）。

---

## v1.0 升級方案：自製繁體 TMP_FontAsset

若你想要真正的繁體字形美學（思源黑體 TC 版本），需要 Unity Editor 重做。流程如下：

### 1. 取得 Noto Sans TC 字體源檔

```
download-noto-tc.bat   ← 將下載 NotoSansTC-Regular.otf 到 fonts/source/
```

或手動從 Google Fonts 下載：<https://fonts.google.com/noto/specimen/Noto+Sans+TC>

### 2. 安裝 Unity 並建立空專案

- Unity Hub: <https://unity.com/download>
- 任意 LTS 版本（建議 2022 LTS 以上）
- 建立 3D 空專案
- Window → Package Manager → 安裝 `TextMeshPro` 套件

### 3. 用 Font Asset Creator 生成

`Window → TextMeshPro → Font Asset Creator`

| 欄位 | 值 |
|---|---|
| Source Font File | `NotoSansTC-Regular.otf` |
| Sampling Point Size | Auto Sizing |
| Padding | 5 |
| Packing Method | Optimum |
| Atlas Resolution | 4096 × 4096 |
| Character Set | Unicode Range (Hex) |
| Character Sequence | `0020-007E,3000-303F,FF00-FFEF,4E00-9FFF` |
| Render Mode | SDFAA |
| Get Kerning Pairs | 取消 |

點 **Generate Font Atlas** → 等候完成 → **Save** → 命名 `NotoSansTC-Regular SDF.asset`

> **注意：** 4096² atlas 約包含 7-9k 字符。若需 CJK 擴展 A 區（罕用字），需更大 atlas 或多張。CoQ 用字應該都在常用區內，不需擴展。

### 4. 用 UABEAvalonia 注入到 sharedassets0.assets

1. 下載 [UABEAvalonia](https://github.com/nesrak1/UABEA/releases)
2. 開啟 `<遊戲目錄>/CoQ_Data/sharedassets0.assets`
3. 找到 `MonoBehaviour` 類型、含 `m_Material` 與 `m_AtlasTextures` 欄位的 TMP_FontAsset
4. 匯出 dump → 編輯 dump 引用新 atlas → 匯入回去
5. 同時替換對應的 Texture2D（atlas 圖）
6. 存檔，覆蓋 `<遊戲目錄>/CoQ_Data/sharedassets0.assets`
7. 把改好的檔案複製到 `fonts/built/sharedassets0.assets`
8. 改 `settings.cfg` 的 `FONT_SOURCE=unity_built`

### 5. 驗證

啟動遊戲，主選單與創角畫面的中文字應為繁體字形（如「臺」而非「台」、「為」而非「为」、「個」而非「个」等對應字）。

---

## download-noto-tc.bat（待新增）

預計下載：

- `NotoSansTC-Regular.otf` — <https://github.com/notofonts/noto-cjk/raw/main/Sans/OTF/TraditionalChinese/NotoSansCJKtc-Regular.otf>
- 約 16MB

存到 `fonts/source/NotoSansTC-Regular.otf`，供 v1.0 升級使用。
