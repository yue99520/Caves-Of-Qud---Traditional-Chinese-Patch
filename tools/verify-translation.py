#!/usr/bin/env python3
# verify-translation.py
#
# 對 source/en 與 source/zh-TW 中對應檔案做結構驗證：
# 確認翻譯版沒有破壞 base64 code、ID、Class、Tile、stringgamestate Value
# 等不該被翻譯的關鍵欄位。
#
# 用法：python tools/verify-translation.py [filename]
# 不指定 filename 則檢查 zh-TW 下所有檔案。
#
# 依賴：Python 3
# 觸發過的根因：EmbarkModules.xml 中 4 個 pregen 的 <code> base64 被
# 人工複製貼上時錯位。導致 NullReferenceException in handleBootEvent。

import re
import sys
from pathlib import Path

PATCH_ROOT = Path(__file__).resolve().parent.parent
EN_DIR = PATCH_ROOT / "source" / "en"
ZH_DIR = PATCH_ROOT / "source" / "zh-TW"


def read(path):
    """讀檔，自動處理 UTF-8 BOM"""
    return path.read_text(encoding="utf-8-sig")


def check_file(name):
    en_path = EN_DIR / name
    zh_path = ZH_DIR / name
    if not en_path.exists():
        return [(name, "原版不存在", str(en_path))]
    if not zh_path.exists():
        return [(name, "翻譯版不存在", str(zh_path))]

    en = read(en_path)
    zh = read(zh_path)
    issues = []

    # 1. base64 <code> 區塊
    en_codes = re.findall(r"<code>([^<]+)</code>", en, re.DOTALL)
    zh_codes = re.findall(r"<code>([^<]+)</code>", zh, re.DOTALL)
    if len(en_codes) != len(zh_codes):
        issues.append((name, "code 區塊數量不符",
                       f"en={len(en_codes)} zh={len(zh_codes)}"))
    else:
        for i, (e, z) in enumerate(zip(en_codes, zh_codes)):
            if e != z:
                issues.append((name, f"code[{i + 1}] 內容不一致",
                               f"en len={len(e)} zh len={len(z)}"))

    # 2. ID 屬性集合
    def attr_set(text, attr):
        return set(re.findall(rf'\b{attr}="([^"]+)"', text))

    for attr in ["ID", "Class", "Prefab", "Genotype", "Faction", "Blueprint"]:
        e_set = attr_set(en, attr)
        z_set = attr_set(zh, attr)
        missing = e_set - z_set
        added = z_set - e_set
        if missing:
            issues.append((name, f"翻譯版漏了 {attr}", str(missing)))
        if added:
            issues.append((name, f"翻譯版多了 {attr}（可能是被翻譯了）", str(added)))

    # 3. Tile 路徑（檔名通常是英文，被翻譯了會找不到圖）
    en_tiles = attr_set(en, "Tile")
    zh_tiles = attr_set(zh, "Tile")
    if en_tiles != zh_tiles:
        diff = en_tiles.symmetric_difference(zh_tiles)
        issues.append((name, "Tile 路徑差異", str(diff)))

    # 4. stringgamestate Value（程式碼鍵，不可譯）
    en_gs = re.findall(r'<stringgamestate[^/>]*Value="([^"]+)"', en)
    zh_gs = re.findall(r'<stringgamestate[^/>]*Value="([^"]+)"', zh)
    if en_gs != zh_gs:
        issues.append((name, "stringgamestate Value 順序/內容不符",
                       f"en={en_gs} zh={zh_gs}"))

    # 5. <name>...</name> 元素是 lookup key，必須與原版 byte-identical
    en_names = re.findall(r"<name>([^<]+)</name>", en)
    zh_names = re.findall(r"<name>([^<]+)</name>", zh)
    if en_names != zh_names:
        issues.append((name, "<name> 元素內容與原版不符（這是 module lookup key，禁止翻譯）",
                       f"en={en_names} zh={zh_names}"))

    # 6. NaturalWeapon / Bite / NaturalFist / NaturalMissileWeapon Inherits 類別的 DisplayName
    #    這些是身體部位，遊戲程式碼會做字串比對；翻譯後造成
    #    QudCyberneticsModule.handleModuleDataChange → GetBlueprintsWithTag 拋 NRE
    forbidden_inherits = {"NaturalWeapon", "NaturalFist", "NaturalMissileWeapon",
                          "Bite", "NaturalEquipment", "TemporaryProjectile",
                          "Base Pseudopod"}
    pattern = (r'<object Name="([^"]+)" Inherits="([^"]*)"[^>]*>'
               r'\s*<part Name="Render"[^/>]*DisplayName="([^"]*)"')
    en_objects = re.findall(pattern, en)
    zh_objects = re.findall(pattern, zh)
    en_disp_map = {(name_a, inh): disp for name_a, inh, disp in en_objects}
    zh_disp_map = {(name_a, inh): disp for name_a, inh, disp in zh_objects}
    for key in en_disp_map:
        if key[1] in forbidden_inherits:
            en_disp = en_disp_map[key]
            zh_disp = zh_disp_map.get(key)
            if zh_disp != en_disp:
                issues.append(
                    (name,
                     f"身體部位 / 天生武器 DisplayName 被翻譯了（{key[1]}）",
                     f"object Name={key[0]!r} en DisplayName={en_disp!r} -> zh={zh_disp!r}"
                    ))

    return issues


def main():
    targets = []
    if len(sys.argv) > 1:
        targets = [sys.argv[1]]
    else:
        targets = sorted(p.name for p in ZH_DIR.glob("*.xml"))

    all_issues = []
    for f in targets:
        issues = check_file(f)
        if issues:
            print(f"\n[X] {f} 有 {len(issues)} 個問題：")
            for _, kind, detail in issues:
                print(f"    - {kind}: {detail}")
            all_issues.extend(issues)
        else:
            print(f"[OK] {f}")

    print()
    if all_issues:
        print(f"總計 {len(all_issues)} 個問題")
        sys.exit(1)
    else:
        print("全部驗證通過")
        sys.exit(0)


if __name__ == "__main__":
    main()
