using BetterGenshinImpact.GameTask.I18n;
using BetterGenshinImpact.GameTask.Model;

namespace BetterGenshinImpact.Core.Host.Runtime;

public sealed class MacTaskParameterPlatform(string gameCultureInfoName) : ITaskParameterPlatform
{
    private string _gameCultureInfoName = GameTextService.ResolveLanguage(gameCultureInfoName);
    public string GameCultureInfoName => Volatile.Read(ref _gameCultureInfoName);

    public void UpdateGameCulture(string value) =>
        Volatile.Write(ref _gameCultureInfoName, GameTextService.ResolveLanguage(value));
}
