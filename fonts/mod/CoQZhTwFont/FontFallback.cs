// CoQZhTwFont - 繁中字體 fallback 注入
//
// 在遊戲啟動時把 Noto Sans TC 加進 TMP 全域 fallback 字體鏈，
// 讓所有 TextMeshPro 文字在原字體找不到中文字符時，
// 自動 fallback 到動態渲染字符。
//
// 觸發機制：CoQ 官方 [HasModSensitiveStaticCache] / [ModSensitiveCacheInit]

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using TMPro;
using UnityEngine;
using UnityEngine.TextCore.LowLevel;

namespace CoQZhTwFont
{
    public static class FontFallbackLoader
    {
        private const string MOD_NAME = "CoQZhTwFont";
        private const string OTF_NAME = "NotoSansTC-Regular.otf";
        private const string LOG_TAG = "[CoQZhTwFont]";

        // Windows 繁中環境常見的 OS 字體名稱，依優先順序嘗試
        private static readonly string[] OS_FONT_CANDIDATES = new[]
        {
            "Noto Sans TC",
            "Noto Sans CJK TC",
            "Microsoft JhengHei",       // 微軟正黑體（繁中 Windows 預設）
            "Microsoft JhengHei UI",
            "PMingLiU",                 // 細明體
            "MingLiU",
            "DFKai-SB",                 // 標楷體
            "Microsoft YaHei",          // 微軟雅黑（簡中字形 fallback）
            "SimSun",
        };

        private static bool _initialized = false;

        public static void Initialize()
        {
            if (_initialized) return;
            _initialized = true;

            try
            {
                Log("===== Init 開始 =====");

                // 1. 報告 TMP_FontAsset.CreateFontAsset 所有可用 overload
                ReportAvailableOverloads();

                // 2. 嘗試從 OTF 檔載入
                string fontPath = ResolveFontPath();
                Log($"OTF 路徑：{fontPath}");

                TMP_FontAsset tmpFont = null;

                // 優先嘗試 OS 字體（直接拿到 Font 物件，可用 8-arg 版本明確指定
                // AtlasPopulationMode.Dynamic，最穩定）
                Log("優先嘗試 OS 字體（最可靠的動態 fallback 路徑）");
                tmpFont = TryLoadFromOS();

                // OS 失敗才走檔案路徑
                if (tmpFont == null && File.Exists(fontPath))
                {
                    Log($"OS 字體失敗，改試 OTF 檔。大小：{new FileInfo(fontPath).Length} bytes");
                    tmpFont = TryLoadFromFile(fontPath);
                }
                else if (tmpFont == null)
                {
                    Log("OTF 檔也不存在，沒有後備路徑");
                }

                if (tmpFont == null)
                {
                    LogError("===== 所有策略失敗，繁中將顯示為方塊 =====");
                    return;
                }

                // 4. 注入到 TMP 全域 fallback
                tmpFont.atlasPopulationMode = AtlasPopulationMode.Dynamic;

                // 詳細傾印 asset 狀態方便診斷
                DumpAssetState(tmpFont);

                var fallbackList = TMP_Settings.fallbackFontAssets;
                if (fallbackList == null)
                {
                    LogError("TMP_Settings.fallbackFontAssets 為 null");
                    return;
                }

                if (fallbackList.Contains(tmpFont))
                {
                    Log("已存在，略過注入");
                }
                else
                {
                    fallbackList.Insert(0, tmpFont);
                    Log($"注入成功；fallback 字體總數：{fallbackList.Count}");
                }

                Log("===== Init 完成 =====");
            }
            catch (Exception ex)
            {
                LogError($"Init 例外：{ex}");
            }
        }

        // 把 TMP_FontAsset.CreateFontAsset 的所有可用 overload 列出，方便診斷
        private static void ReportAvailableOverloads()
        {
            try
            {
                var methods = typeof(TMP_FontAsset).GetMethods(BindingFlags.Public | BindingFlags.Static)
                    .Where(m => m.Name == "CreateFontAsset")
                    .ToArray();
                Log($"TMP_FontAsset.CreateFontAsset 共 {methods.Length} 個 overload：");
                foreach (var m in methods)
                {
                    var ps = m.GetParameters();
                    var sig = string.Join(", ", ps.Select(p => $"{p.ParameterType.Name} {p.Name}"));
                    Log($"  ({sig})");
                }
            }
            catch (Exception ex)
            {
                Log($"ReportAvailableOverloads 失敗：{ex.Message}");
            }
        }

        private static string ResolveFontPath()
        {
            string modDir = Path.Combine(Application.persistentDataPath, "Mods", MOD_NAME);
            return Path.Combine(modDir, OTF_NAME);
        }

        private static TMP_FontAsset TryLoadFromFile(string fontPath)
        {
            // 路徑統一用反斜線（Windows 慣用）以避免 FontEngine 偶發 bug
            string normalizedPath = fontPath.Replace('/', Path.DirectorySeparatorChar);
            Log($"嘗試從檔案載入：{normalizedPath}");

            // 純 reflection：不依賴 compile-time 簽章。對所有 string 為首參數的 CreateFontAsset
            // overload 都嘗試呼叫，依參數個數降序，從最詳細到最簡潔。
            try
            {
                var stringOverloads = typeof(TMP_FontAsset).GetMethods(BindingFlags.Public | BindingFlags.Static)
                    .Where(m => m.Name == "CreateFontAsset" &&
                                m.GetParameters().Length > 0 &&
                                m.GetParameters()[0].ParameterType == typeof(string))
                    .OrderByDescending(m => m.GetParameters().Length)
                    .ToArray();
                Log($"找到 {stringOverloads.Length} 個 string-based CreateFontAsset overload");

                foreach (var method in stringOverloads)
                {
                    var ps = method.GetParameters();
                    var sig = string.Join(",", ps.Select(p => p.ParameterType.Name));
                    Log($"  嘗試 ({sig})");

                    object[] args = new object[ps.Length];
                    args[0] = normalizedPath;
                    for (int i = 1; i < ps.Length; i++)
                    {
                        args[i] = BuildArgFor(ps[i]);
                    }

                    try
                    {
                        var result = method.Invoke(null, args) as TMP_FontAsset;
                        if (result != null)
                        {
                            Log($"  成功：{result.name}");
                            return result;
                        }
                        Log("  返回 null");
                    }
                    catch (Exception ex)
                    {
                        Log($"  例外：{(ex.InnerException ?? ex).GetType().Name}: {(ex.InnerException ?? ex).Message}");
                    }
                }
            }
            catch (Exception ex) { Log($"檔案策略整體例外：{ex.Message}"); }

            return null;
        }

        // 給特定型別/名稱的參數選一個合理的預設值（CreateFontAsset 用）
        private static object BuildArgFor(ParameterInfo p)
        {
            // 有預設值就用預設值
            if (p.HasDefaultValue) return p.DefaultValue;

            // 依參數名稱猜合理值
            string n = p.Name?.ToLowerInvariant() ?? "";
            Type t = p.ParameterType;

            if (t == typeof(int))
            {
                if (n.Contains("face")) return 0;
                if (n.Contains("sampling") || n.Contains("pointsize")) return 90;
                if (n.Contains("padding")) return 9;
                if (n.Contains("width") || n.Contains("height")) return 1024;
                return 0;
            }
            if (t == typeof(bool))
            {
                if (n.Contains("multi") || n.Contains("atlas")) return true;
                return false;
            }
            if (t.IsEnum)
            {
                // GlyphRenderMode → SDFAA
                if (t.Name.Contains("GlyphRenderMode"))
                {
                    foreach (var name in new[] { "SDFAA", "SDF", "RASTER", "SMOOTH" })
                    {
                        if (Enum.IsDefined(t, name)) return Enum.Parse(t, name);
                    }
                }
                // AtlasPopulationMode → Dynamic
                if (t.Name.Contains("AtlasPopulationMode"))
                {
                    if (Enum.IsDefined(t, "Dynamic")) return Enum.Parse(t, "Dynamic");
                }
                // 其他 enum 取第一個值
                var values = Enum.GetValues(t);
                if (values.Length > 0) return values.GetValue(0);
                return 0;
            }
            if (t.IsValueType) return Activator.CreateInstance(t);
            return null;
        }

        private static TMP_FontAsset TryLoadFromOS()
        {
            // 列出 OS 已安裝字體中疑似 CJK 的部分（前 30 個全部字體略過避免 log 太長）
            string[] cjkLike = new string[0];
            try
            {
                var allOsFonts = Font.GetOSInstalledFontNames();
                Log($"OS 已安裝字體共 {allOsFonts.Length} 個");
                cjkLike = allOsFonts.Where(n =>
                    n.IndexOf("CJK", StringComparison.OrdinalIgnoreCase) >= 0 ||
                    n.IndexOf("Han", StringComparison.OrdinalIgnoreCase) >= 0 ||
                    n.IndexOf("Hei", StringComparison.OrdinalIgnoreCase) >= 0 ||
                    n.IndexOf("Ming", StringComparison.OrdinalIgnoreCase) >= 0 ||
                    n.IndexOf("Kai", StringComparison.OrdinalIgnoreCase) >= 0 ||
                    n.IndexOf("Sun", StringComparison.OrdinalIgnoreCase) >= 0 ||
                    n.IndexOf("Noto", StringComparison.OrdinalIgnoreCase) >= 0 ||
                    n.IndexOf("Jheng", StringComparison.OrdinalIgnoreCase) >= 0 ||
                    n.IndexOf("YaHei", StringComparison.OrdinalIgnoreCase) >= 0 ||
                    n.IndexOf("正黑") >= 0 || n.IndexOf("雅黑") >= 0 ||
                    n.IndexOf("明體") >= 0 || n.IndexOf("楷體") >= 0 ||
                    n.IndexOf("黑體") >= 0).ToArray();
                Log($"OS 中疑似 CJK 字體：{cjkLike.Length} 個");
                foreach (var n in cjkLike) Log($"  CJK? '{n}'");
            }
            catch (Exception ex) { Log($"列出 OS 字體失敗：{ex.Message}"); }

            // 候選清單 = 預設候選 + OS 中找到的所有 CJK-like 字體（去重）
            var candidates = new List<string>(OS_FONT_CANDIDATES);
            foreach (var n in cjkLike)
                if (!candidates.Contains(n))
                    candidates.Add(n);

            foreach (var name in candidates)
            {
                try
                {
                    Log($"嘗試 OS 字體：'{name}'");
                    var osFont = Font.CreateDynamicFontFromOSFont(name, 32);
                    if (osFont == null)
                    {
                        Log("  CreateDynamicFontFromOSFont 返回 null");
                        continue;
                    }
                    Log($"  Font 物件取得：name='{osFont.name}', fontNames=[{string.Join(",", osFont.fontNames ?? new string[0])}]");

                    // 優先用 8-arg 版本：明確指定 AtlasPopulationMode.Dynamic + multi-atlas
                    var fontOverloads = typeof(TMP_FontAsset).GetMethods(BindingFlags.Public | BindingFlags.Static)
                        .Where(m => m.Name == "CreateFontAsset" &&
                                    m.GetParameters().Length > 0 &&
                                    m.GetParameters()[0].ParameterType == typeof(Font))
                        .OrderByDescending(m => m.GetParameters().Length)
                        .ToArray();

                    foreach (var method in fontOverloads)
                    {
                        var ps = method.GetParameters();
                        var sig = string.Join(",", ps.Select(p => p.ParameterType.Name));
                        Log($"  嘗試 (Font, ...) overload：({sig})");

                        object[] args = new object[ps.Length];
                        args[0] = osFont;
                        for (int i = 1; i < ps.Length; i++) args[i] = BuildArgFor(ps[i]);

                        try
                        {
                            var result = method.Invoke(null, args) as TMP_FontAsset;
                            if (result != null && IsValidFontAsset(result))
                            {
                                Log($"  ✓ 成功且有效：{result.name}");
                                return result;
                            }
                            Log(result == null ? "  返回 null" : $"  返回但 asset 無效：name='{result.name}'");
                        }
                        catch (Exception ex)
                        {
                            Log($"  例外：{(ex.InnerException ?? ex).GetType().Name}: {(ex.InnerException ?? ex).Message}");
                        }
                    }
                }
                catch (Exception ex) { Log($"  外層例外：{ex.GetType().Name}: {ex.Message}"); }
            }

            return null;
        }

        // 判斷 TMP_FontAsset 是否真的有用（能渲染字符）
        private static bool IsValidFontAsset(TMP_FontAsset asset)
        {
            if (asset == null) return false;
            // 名稱空 + 沒 source font + 沒 face info → 大概是空殼
            bool hasName = !string.IsNullOrEmpty(asset.name);
            bool hasSource = asset.sourceFontFile != null;
            try
            {
                bool hasFace = asset.faceInfo.familyName != null;
                Log($"    驗證：hasName={hasName} hasSource={hasSource} hasFace={hasFace} familyName='{asset.faceInfo.familyName}'");
                return hasName || hasSource || hasFace;
            }
            catch
            {
                return hasName || hasSource;
            }
        }

        private static void DumpAssetState(TMP_FontAsset a)
        {
            try
            {
                Log($"asset.name='{a.name}'");
                Log($"asset.sourceFontFile={(a.sourceFontFile != null ? a.sourceFontFile.name : "null")}");
                Log($"asset.atlasPopulationMode={a.atlasPopulationMode}");
                try { Log($"asset.faceInfo.familyName='{a.faceInfo.familyName}', styleName='{a.faceInfo.styleName}', pointSize={a.faceInfo.pointSize}"); }
                catch (Exception ex) { Log($"  faceInfo 取不到：{ex.Message}"); }
                try { Log($"asset.glyphTable.Count={a.glyphTable?.Count ?? -1}"); } catch { }
                try { Log($"asset.characterTable.Count={a.characterTable?.Count ?? -1}"); } catch { }
            }
            catch (Exception ex) { Log($"DumpAssetState 例外：{ex.Message}"); }
        }

        private static void Log(string msg) => UnityEngine.Debug.Log($"{LOG_TAG} {msg}");
        private static void LogError(string msg) => UnityEngine.Debug.LogError($"{LOG_TAG} {msg}");
    }


    // ============================================================
    //  觸發點：CoQ 官方 [HasModSensitiveStaticCache] 機制
    // ============================================================
    [XRL.HasModSensitiveStaticCache]
    public static class CoQZhTwFontInit
    {
        [XRL.ModSensitiveCacheInit]
        public static void Init()
        {
            FontFallbackLoader.Initialize();
        }
    }


    // ============================================================
    //  雙保險：靜態建構子（assembly 載入時自動跑）
    // ============================================================
    public static class CoQZhTwFontStaticBootstrap
    {
        static CoQZhTwFontStaticBootstrap()
        {
            try { FontFallbackLoader.Initialize(); }
            catch { }
        }
        public static void Touch() { }
    }
}
