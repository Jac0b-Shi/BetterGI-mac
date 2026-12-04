using BetterGenshinImpact.Core.Config;
using BetterGenshinImpact.Model;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.Json;

namespace BetterGenshinImpact.GameTask.AutoSkip.Assets;

public class HangoutConfig : Singleton<HangoutConfig>
{
    /// <summary>
    /// 角色 -> 结局 -> 该结局的选项关键词
    /// </summary>
    public Dictionary<string, Dictionary<string, List<string>>> HangoutOptions;

    /// <summary>
    /// 全部角色名
    /// </summary>
    public List<string> HangoutCharacters;

    /// <summary>
    /// 角色 -> 该角色的结局名列表
    /// </summary>
    public Dictionary<string, List<string>> HangoutEndings;

    private HangoutConfig()
    {
        // 邀约分支选项
        string hangoutJson = File.ReadAllText(Global.Absolute(@"GameTask\AutoSkip\Assets\hangout.json"));
        HangoutOptions = JsonSerializer.Deserialize<Dictionary<string, Dictionary<string, List<string>>>>(hangoutJson,
            ConfigJson.Options) ?? throw new Exception("hangout.json deserialize failed");
        HangoutCharacters = new List<string>(HangoutOptions.Keys);
        HangoutEndings = HangoutOptions.ToDictionary(pair => pair.Key, pair => new List<string>(pair.Value.Keys));
    }

    // Older settings stored the character and title in one string. Match the title,
    // since the current data also corrects the ending order for several characters.
    public (string Character, string Ending) ResolveSelection(string character, string ending)
    {
        if (!string.IsNullOrEmpty(character))
        {
            return HangoutEndings.TryGetValue(character, out var endings)
                ? (character, endings.Contains(ending) ? ending : string.Empty)
                : (string.Empty, string.Empty);
        }

        if (string.IsNullOrEmpty(ending))
        {
            return (string.Empty, string.Empty);
        }

        foreach (var (name, endings) in HangoutEndings)
        {
            var prefix = name.Replace(" ", string.Empty, StringComparison.Ordinal) + "结局";
            if (!ending.StartsWith(prefix, StringComparison.Ordinal))
            {
                continue;
            }

            var title = NormalizeTitle(ending);
            title = title switch
            {
                "第1堂课" => "第一堂课",
                "园丁与园圃" => "园丁与苗圃",
                "绝不被骗3人组" => "绝不被骗三人组",
                "接下来是商务密谈" => "接下来是商业密谈",
                "趁着光景正好" => "趁这光景正好",
                "下下次一定" => "战略性撤退",
                "当1切结束后" => "当一切结束的时候",
                "如翱翔在天际" => "如在天际翱翔",
                "最安稳的休息" => "最安稳的休憩",
                "难测的猫咪们" => "难揣测的猫咪们",
                "我只喝了1点点" => "我只喝了一点点",
                "岩间休憩" => "岩间稍憩",
                "独1无2的诺艾尔" => "独一无二的诺艾尔",
                "不亏是A级委托" => "不愧是A级委托",
                "辛运的可能性" => "幸运的可能性",
                "难抵热力" => "难敌热力",
                _ => title,
            };
            var matches = endings.Where(e => NormalizeTitle(e) == title).Take(2).ToArray();
            return (name, matches.Length == 1 ? matches[0] : string.Empty);
        }

        return (string.Empty, string.Empty);
    }

    private static string NormalizeTitle(string value)
    {
        var separator = value.IndexOf(':');
        return new string(value.Skip(separator + 1).Where(char.IsLetterOrDigit).ToArray());
    }

    public List<string>? GetOptions(string character, string ending)
    {
        (character, ending) = ResolveSelection(character, ending);
        if (string.IsNullOrEmpty(character) || string.IsNullOrEmpty(ending))
        {
            return null;
        }

        return HangoutOptions.TryGetValue(character, out var endings)
               && endings.TryGetValue(ending, out var options)
            ? options
            : null;
    }
}
