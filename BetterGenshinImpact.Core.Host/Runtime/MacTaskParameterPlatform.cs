using BetterGenshinImpact.GameTask.I18n;
using BetterGenshinImpact.GameTask.Model;

namespace BetterGenshinImpact.Core.Host.Runtime;

public sealed class MacTaskParameterPlatform(string gameCultureInfoName) : ITaskParameterPlatform
{
    public string GameCultureInfoName { get; } = GameTextService.ResolveLanguage(gameCultureInfoName);
}
