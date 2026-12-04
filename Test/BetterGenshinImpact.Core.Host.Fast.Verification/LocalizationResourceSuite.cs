using BetterGenshinImpact.GameTask.I18n;
using BetterGenshinImpact.Verification.Framework;

namespace BetterGenshinImpact.Core.Host.Fast.Verification;

public sealed class LocalizationResourceSuite : IVerificationSuite
{
    public string Name => "localization-resources";

    public Task RunAsync(VerificationContext context, CancellationToken cancellationToken)
    {
        var directory = Path.Combine(AppContext.BaseDirectory, "GameTask", "I18n");
        var gameText = new GameTextService(directory);
        foreach (var language in GameTextService.SupportedLanguages)
        {
            cancellationToken.ThrowIfCancellationRequested();
            context.Require(
                gameText.TryGet(GameTextKeys.Common.Skip, language, out _),
                $"Game recognition text is unavailable for {language}.");
        }

        context.Require(
            gameText.Get(GameTextKeys.Common.Skip, "EN") == "Skip" &&
            gameText.Get(GameTextKeys.Common.Use, "zh-Hans") == "使用" &&
            gameText.Get(GameTextKeys.Common.Use, "ja") == "使用",
            "Game recognition text did not load the selected language and fallback.");
        return Task.CompletedTask;
    }
}
