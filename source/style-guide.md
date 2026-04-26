# Caves of Qud 繁體中文翻譯風格指南

## 0. 核心原則

CoQ 是一款結合科幻、奇幻、廢土與超現實的獨立 roguelike。世界觀是「萬年後的未來」，殘存文明被巨大時光摧殘，知識斷裂、生物突變、機械化石遍佈。語言風格混合了**古英語**、**生物學術語**、**科幻黑話**與**作者自創詞**（如 splayed、salt-strewn 之類）。

**翻譯目標：**
- 字面準確 ＞ 意譯流暢（CoQ 玩家在意原作品味）
- 保留怪異感：作者刻意用怪異字眼，譯文也應顯得獨特
- 文白並用：歷史/碑文/書本用偏文言；對話用現代口語
- 一致性大於精彩：先有 glossary 再翻譯

## 1. 整體調性

| 場景 | 文體 | 例 |
|---|---|---|
| 古文/碑文/古老書籍 | 文言/半文言 | 「悠遠星河，殞落如塵；庫德蒼穹，再無歸途。」 |
| 學者/智者 NPC 對話 | 雅言、含古字 | 「水盟乃一種儀式，遠在文字之先。」 |
| 一般 NPC 對話 | 現代口語 | 「喂，要交易嗎？」 |
| UI / 系統訊息 | 簡潔精準 | 「庫存已滿。」「冷卻中：5 回合。」 |
| 技能/突變/物品描述 | 教學語氣 | 「揮舞斧頭時，有 75% 機率劈裂目標護甲。」 |

## 2. 標點符號

- 全形：`，。：；！？「」『』（）【】——……`
- 範圍/區間：用 `～` 或 `~`（保留遊戲變數的 `~CmdMove` 前綴 `~`）
- 數字、英文、變數保持半形
- 中英之間**不加空格**（除非緊接英文片語可讀性差）
- 例外：保留遊戲變數標記前後的空格
  - `=subject=` 之後若接中文需斷開，建議：`=subject= 看著你` 而非 `=subject=看著你`（避免變數替換邊界錯誤）

## 3. 第二人稱

- 玩家視角：一律用「你」
- 雅言場景下若敘事人對玩家用敬稱：可用「您」（但這在 CoQ 罕見）
- 戲謔/友誼語境的 NPC：用「你」
- 對 player 自稱者：「我」「咱」「俺」依角色性格選擇

## 4. 專有名詞處理

### 4.1 地名
- 已有中文社群通用譯名 → 沿用
- 沒有 → 音譯為主，意譯為輔
  - Joppa → 喬帕（音譯）
  - Salt Marsh → 鹽沼（意譯）
  - Six Day Stilt → 六日竹高（半音半意，依詩意調整）

### 4.2 人名
- 一律音譯，盡量符合中文人名語感
- 用字選擇避開過於現代或網絡感的字
- Argyve → 阿吉夫
- Mehmet → 邁哈邁特

### 4.3 種族/派系
- 主要派系優先音譯：
  - Qud → 庫德
  - Hindren → 鹿親（hin- + -dren，hindren 是 deer 的擬古字，「鹿親」帶古意）
- 怪物/物種一般物種採意譯：
  - dawnglider → 曦翔者
  - knollworm → 圓墳蟲

### 4.4 突變、技能、物品名
- 意譯為主，音譯只用於少見的人名、品牌
- 突變：照功能取名，保留 CoQ 特有的怪異感
  - Splayed Wave → 散裂波
  - Photosynthetic Skin → 光合膚
  - Stinger (Paralyzing Venom) → 螫針（麻痺毒）
- 技能：直譯為主
  - Acrobatics → 體術
  - Cleave → 劈裂
  - Decapitate → 斬首

## 5. 變數與標記

**遊戲在文字中插入動態替換的變數，這些絕對不可翻譯：**

| 模式 | 說明 | 範例 |
|---|---|---|
| `={var}=` | 通用變數替換 | `={subject}= 走過來` |
| `=subject=` `=object=` | 性別/代名詞 | `=subject.heShe= 看著你` |
| `=player.X=` | 玩家屬性 | `=player.waterRitualLiquid=` |
| `~CmdXxx` | 鍵位 / 控制提示 | `按 ~CmdMove 移動` |
| `{{COLOR\|文字}}` | 顏色標記，COLOR 是 W/R/G/B/y/m/c/k 等 | `{{W\|警告}}` → 文字會變色 |
| `{{?Tag\|文字}}` | 條件文字 | `{{?KB\|請按鍵盤}}` |
| `~` | 隨機選項分隔（在 `<text>` 內多選一） | `好的~~當然~~沒問題` |
| `\n` 換行 | 真實換行符 | 可保留或改為文章式段落 |
| `&{...}` | 屬性引用 | `&{Strength}` |

**範例：**
英文：`{{W|1. Walk around}}\n\n{{?KB|Move by pressing directional keys (~CmdMoveN, ~CmdMoveE, etc).}}`
繁中：`{{W|1. 移動}}\n\n{{?KB|按方向鍵（~CmdMoveN、~CmdMoveE 等）移動。}}`

## 6. 性別與代名詞

中文沒有英文那麼多代名詞變體，但 `Genders.xml` 中的 Subjective/Objective/PossessiveAdjective 等仍要對應。原則：

| 英文 | 繁中 |
|---|---|
| he / him / his / himself | 他 / 他 / 他的 / 他自己 |
| she / her / her / herself | 她 / 她 / 她的 / 她自己 |
| they / them / their / themselves | 他們 / 他們 / 他們的 / 他們自己 |
| it / it / its / itself | 它 / 它 / 它的 / 它自己 |
| you / you / your / yourself | 你 / 你 / 你的 / 你自己 |

**neopronouns**（sie/xe/ze 等）：
- 中文無對應，統一映射到「他」（中文的「他」原本就是性別中立）
- 第二人稱介紹型對話可加註「他（採用中性代名詞）」說明，但代名詞欄位本身只填「他」

## 7. 數字、單位

- 數字保持阿拉伯數字
- 單位用繁中對應：rounds → 回合，turn → 輪、cells → 格、seconds → 秒
- 屬性縮寫保留：DV/AV/HP/MP/Str/Agi/Int/Tou/Ego/Will（玩家熟悉這些）

## 8. 顏色標記與動態變色

CoQ 用 `{{X|...}}` 給文字上色，X 為單字母代碼：

| 代碼 | 顏色 | 用途 |
|---|---|---|
| W | 白 | 強調 |
| Y / y | 黃 | 提示、可互動 |
| R / r | 紅 | 警告、敵人 |
| G / g | 綠 | 增益、植物 |
| B / b | 藍 | 心智系、水 |
| M / m | 洋紅 | 突變、特殊 |
| C / c | 青 | 機械 |

翻譯時保留標記，只翻內容。例：
`{{R|警告：}}你的水快沒了。`

## 9. 不翻譯的內容

### 變數標記
- 變數：`=...=`、`{{...|...}}`、`~CmdXxx`、`&{...}`、`{{c|&#249;}}`（項目符號）

### XML 屬性
- `ID="..."` — 內部 ID
- `Class="..."` — C# class 名稱
- `Tile="..."` — 圖檔路徑
- `Name="..."` on `<gender>`、`<mutation>` — 跨檔 cross-reference
- `Genotype="..."`、`Faction="..."`、`Blueprint="..."` — 跨檔引用
- stringgamestate `Value="..."` — 程式碼 enum 值
- 邏輯運算字（Yes/No 在 `Default=` 屬性、`Requires=` 條件中）—— **請保留 Yes/No**；只 `DisplayText=` 才翻譯
- `Category="..."` — 分組鍵（為避風險建議保留英文）

### XML 元素內容
- **`<name>...</name>`** — **module lookup key，絕對禁止翻譯**（v0.3 EmbarkModules.xml 踩過此雷）
- `<code>...</code>` — base64 編碼角色資料
- `<icon>...`、`<grid>...` — 圖形結構

### 可以翻譯的
- `<title>...</title>`、`<description>...</description>`、`<text>...</text>` — 顯示文字
- `DisplayText=`、`DisplayName=`、`SearchKeywords=` — 永遠是顯示用
- `Title=` on `<mode>`/`<type>`/`<pregen>` — 經測試安全
- Genders.xml 的 `Subjective=`、`Objective=` 等代名詞 — 經測試安全

### 翻譯後必跑驗證

```bash
python tools/verify-translation.py
```

確認 base64、ID、Class、Tile、stringgamestate Value、`<name>` 元素都跟原版 byte-identical。

## 10. 翻譯流程

1. **新詞先入 glossary**：遇到陌生詞，先查 glossary.tsv；若沒有，討論後加入（一致性比個人偏好重要）
2. **批次處理**：一個檔案一次性翻完，避免風格漂移
3. **保留原文格式**：行數、空白、tag 結構盡量不變
4. **校對檢查**：
   - 變數標記是否完整保留
   - 顏色標記是否成對
   - 隨機分隔符 `~` 是否正確
   - 標點是否全形（中文範圍內）
   - 不該翻譯的 attribute 是否保留英文

## 11. 不確定時

- 寧可保留英文加註中文（如 `Cudgel（短棍）`），也不要瞎翻
- 在 `source/zh-TW/<檔名>` 開頭可加 XML 註解 `<!-- TODO: ... -->` 標出疑問
- glossary 是活文件，遇分歧立刻討論並更新
