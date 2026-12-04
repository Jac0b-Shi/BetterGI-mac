using System.Text.Json;
using System.Text.Json.Nodes;
using BetterGenshinImpact.Core.Config;
using BetterGenshinImpact.GameTask.AutoBoss;
using BetterGenshinImpact.GameTask.AutoCook;
using BetterGenshinImpact.GameTask.AutoDomain;
using BetterGenshinImpact.GameTask.AutoFight;
using BetterGenshinImpact.GameTask.AutoCombo.ComboBuild;
using BetterGenshinImpact.GameTask.AutoFishing;
using BetterGenshinImpact.GameTask.AutoArtifactSalvage;
using BetterGenshinImpact.GameTask.AutoMusicGame;
using BetterGenshinImpact.GameTask.AutoWood;
using BetterGenshinImpact.GameTask.AutoLeyLineOutcrop;
using BetterGenshinImpact.GameTask.AutoStygianOnslaught;
using BetterGenshinImpact.GameTask.AutoGeniusInvokation;
using BetterGenshinImpact.GameTask.Common.Element.Assets;
using BetterGenshinImpact.GameTask.GetGridIcons;
using BetterGenshinImpact.GameTask.Model.GameUI;
using BetterGenshinImpact.GameTask.UseRedeemCode;
using BetterGenshinImpact.Helpers.Extensions;
using Newtonsoft.Json.Linq;

namespace BetterGenshinImpact.Core.Host.Runtime;

public sealed class SoloTaskSettingsCatalog(RuntimeLayout layout)
{
    private readonly object _lock = new();
    private Action<AutoFightConfig>? _autoFightConfigUpdated;
    private Action<AutoFishingConfig>? _autoFishingConfigUpdated;
    public bool AutoFishingSaveScreenshotOnKeyTick { get; private set; }
    public int AutoWoodRoundNum { get; private set; }
    public int AutoWoodDailyMaxCount { get; private set; } = 2000;
    public bool ScreenshotEnabled
    {
        get
        {
            lock (_lock)
            {
                return CommonSettingsCatalog.ScreenshotEnabled(LoadRoot());
            }
        }
    }

    public bool IsAvailable(string name) => name is
        "AutoGeniusInvokation" or "AutoCook" or "AutoFishing" or "AutoWood" or
        "AutoMusicGame" or "AutoAlbum" or "AutoBoss" or "AutoFight" or
        "AutoDomain" or "AutoArtifactSalvage" or "AutoLeyLineOutcrop" or
        "AutoStygianOnslaught" or "AutoRedeemCode" or "GetGridIcons" or "AutoCombo" or "AutoComboRun";

    public void AttachAutoFightConfigUpdated(Action<AutoFightConfig> callback) =>
        _autoFightConfigUpdated = callback ?? throw new ArgumentNullException(nameof(callback));

    public void AttachAutoFishingConfigUpdated(Action<AutoFishingConfig> callback) =>
        _autoFishingConfigUpdated = callback ?? throw new ArgumentNullException(nameof(callback));

    public AutoFishingTaskParam BuildAutoFishingTaskParam()
    {
        lock (_lock)
        {
            var root = LoadRoot();
            var config = LoadConfig<AutoFishingConfig>(root, "autoFishingConfig");
            return AutoFishingTaskParam.BuildFromConfig(
                config,
                CommonSettingsCatalog.ScreenshotEnabled(root) &&
                AutoFishingSaveScreenshotOnKeyTick);
        }
    }

    public AutoGeniusInvokationConfig BuildAutoGeniusInvokationConfig()
    {
        lock (_lock)
        {
            return LoadConfig<AutoGeniusInvokationConfig>(
                LoadRoot(), "autoGeniusInvokationConfig");
        }
    }

    public AutoMusicGameConfig BuildAutoMusicGameConfig()
    {
        lock (_lock)
        {
            return LoadConfig<AutoMusicGameConfig>(
                LoadRoot(), "autoMusicGameConfig");
        }
    }

    public GetGridIconsConfig BuildGetGridIconsConfig()
    {
        lock (_lock)
        {
            return LoadConfig<GetGridIconsConfig>(
                LoadRoot(), "getGridIconsConfig");
        }
    }

    public string GetTcgStrategy()
    {
        lock (_lock)
        {
            var config = LoadConfig<AutoGeniusInvokationConfig>(
                LoadRoot(), "autoGeniusInvokationConfig");
            if (string.IsNullOrWhiteSpace(config.StrategyName))
                throw new InvalidOperationException("AutoGeniusInvokation strategy is not selected.");
            var folder = Path.Combine(layout.UserPath, "AutoGeniusInvokation");
            var path = Path.Combine(folder, config.StrategyName + ".txt");
            if (!File.Exists(path))
                throw new FileNotFoundException(
                    $"AutoGeniusInvokation strategy does not exist: {config.StrategyName}", path);
            return File.ReadAllText(path);
        }
    }

    public AutoLeyLineOutcropConfig BuildAutoLeyLineOutcropConfig()
    {
        lock (_lock)
        {
            var root = LoadRoot();
            var config = LoadConfig<AutoLeyLineOutcropConfig>(
                root, "autoLeyLineOutcropConfig");
            if (NormalizeLeyLineOutcropType(config))
            {
                root["autoLeyLineOutcropConfig"] =
                    JsonSerializer.SerializeToNode(config, ConfigJson.Options);
                SaveRoot(root);
            }
            return config;
        }
    }

    public AutoStygianOnslaughtConfig BuildAutoStygianOnslaughtConfig()
    {
        lock (_lock)
        {
            return LoadConfig<AutoStygianOnslaughtConfig>(
                LoadRoot(), "autoStygianOnslaughtConfig");
        }
    }

    public (string? DefaultStrategyName, int ArtifactSalvageStar)
        BuildAutoStygianOnslaughtDefaults()
    {
        lock (_lock)
        {
            var root = LoadRoot();
            var autoFight = LoadConfig<AutoFightConfig>(root, "autoFightConfig");
            var artifact = LoadConfig<AutoArtifactSalvageConfig>(
                root, "autoArtifactSalvageConfig");
            return (autoFight.StrategyName, ParseArtifactStar(artifact.MaxArtifactStar));
        }
    }

    public object Get(string name)
    {
        lock (_lock)
        {
            var root = LoadRoot();
            return name switch
            {
                "AutoCombo" or "AutoComboRun" => Describe(LoadConfig<AutoComboBuildConfig>(root, "autoComboBuildConfig")),
                "AutoGeniusInvokation" => Describe(
                    LoadConfig<AutoGeniusInvokationConfig>(
                        root, "autoGeniusInvokationConfig")),
                "AutoCook" => Describe(LoadConfig<AutoCookConfig>(root, "autoCookConfig")),
                "AutoFishing" => Describe(
                    LoadConfig<AutoFishingConfig>(root, "autoFishingConfig"), root),
                "AutoWood" => Describe(LoadConfig<AutoWoodConfig>(root, "autoWoodConfig")),
                "AutoMusicGame" or "AutoAlbum" => Describe(
                    LoadConfig<AutoMusicGameConfig>(root, "autoMusicGameConfig"), name),
                "AutoBoss" => Describe(LoadConfig<AutoBossConfig>(root, "autoBossConfig")),
                "AutoFight" => Describe(LoadConfig<AutoFightConfig>(root, "autoFightConfig")),
                "AutoDomain" => Describe(
                    LoadConfig<AutoDomainConfig>(root, "autoDomainConfig"),
                    LoadConfig<AutoFightConfig>(root, "autoFightConfig"),
                    LoadConfig<AutoArtifactSalvageConfig>(root, "autoArtifactSalvageConfig")),
                "AutoArtifactSalvage" => Describe(
                    LoadConfig<AutoArtifactSalvageConfig>(root, "autoArtifactSalvageConfig")),
                "AutoLeyLineOutcrop" => DescribeAutoLeyLineOutcrop(root),
                "AutoStygianOnslaught" => Describe(
                    LoadConfig<AutoStygianOnslaughtConfig>(root, "autoStygianOnslaughtConfig"),
                    LoadConfig<AutoArtifactSalvageConfig>(root, "autoArtifactSalvageConfig")),
                "AutoRedeemCode" => Describe(
                    LoadConfig<AutoRedeemCodeConfig>(root, "autoRedeemCodeConfig")),
                "GetGridIcons" => Describe(
                    LoadConfig<GetGridIconsConfig>(root, "getGridIconsConfig")),
                _ => throw Unavailable(name),
            };
        }
    }

    public object Save(string name, JObject settings)
    {
        return name switch
        {
            "AutoCombo" or "AutoComboRun" => SaveAutoCombo(settings),
            "AutoGeniusInvokation" => SaveAutoGeniusInvokation(settings),
            "AutoCook" => SaveAutoCook(settings),
            "AutoFishing" => SaveAutoFishing(settings),
            "AutoWood" => SaveAutoWood(settings),
            "AutoMusicGame" or "AutoAlbum" => SaveAutoMusicGame(settings, name),
            "AutoBoss" => SaveAutoBoss(settings),
            "AutoFight" => SaveAutoFight(settings),
            "AutoDomain" => SaveAutoDomain(settings),
            "AutoArtifactSalvage" => SaveAutoArtifactSalvage(settings),
            "AutoLeyLineOutcrop" => SaveAutoLeyLineOutcrop(settings),
            "AutoStygianOnslaught" => SaveAutoStygianOnslaught(settings),
            "AutoRedeemCode" => SaveAutoRedeemCode(settings),
            "GetGridIcons" => SaveGetGridIcons(settings),
            _ => throw Unavailable(name),
        };
    }

    private static object Describe(AutoComboBuildConfig config) => new
    {
        name = "AutoCombo",
        provider = AutoComboLlmProvider.Normalize(config.Provider),
        planningLlmEndpoint = config.PlanningLlmEndpoint,
        modelName = config.ModelName,
        apiKey = config.ApiKey,
        apiKeyKind = "secret",
        extraPrompt = config.ExtraPrompt,
    };

    public async Task<object> FetchAutoComboModelsAsync(JObject settings, CancellationToken ct)
    {
        var (models, correctedEndpoint) = await AutoComboModelListFetcher.FetchAsync(
            settings["provider"]?.Value<string>() ?? AutoComboLlmProvider.Default,
            RequiredString(settings, "planningLlmEndpoint"), RequiredString(settings, "apiKey"), ct);
        return new { models, correctedEndpoint };
    }

    private object SaveAutoCombo(JObject settings)
    {
        var provider = AutoComboLlmProvider.Normalize(settings["provider"]?.Value<string>());
        var endpoint = RequiredString(settings, "planningLlmEndpoint").Trim();
        if (provider != AutoComboLlmProvider.FishRelief && endpoint.Length > 0 &&
            (!Uri.TryCreate(endpoint, UriKind.Absolute, out var uri) ||
             uri.Scheme is not ("http" or "https") ||
             (uri.Scheme == "http" && !uri.IsLoopback) ||
             !string.IsNullOrEmpty(uri.UserInfo)))
            throw new ArgumentException("LLM endpoint must use HTTPS; HTTP is allowed only for loopback, without URL credentials.");
        lock (_lock)
        {
            var root = LoadRoot();
            var section = root["autoComboBuildConfig"] as JsonObject ?? [];
            section["provider"] = provider;
            section["planningLlmEndpoint"] = endpoint;
            section["modelName"] = RequiredString(settings, "modelName").Trim();
            section["apiKey"] = RequiredString(settings, "apiKey");
            section["extraPrompt"] = RequiredString(settings, "extraPrompt");
            root["autoComboBuildConfig"] = section;
            SaveRoot(root);
            return Describe(LoadConfig<AutoComboBuildConfig>(root, "autoComboBuildConfig"));
        }
    }

    private object SaveGetGridIcons(JObject settings)
    {
        var gridNameValue = RequiredString(settings, "gridName");
        if (!Enum.TryParse<GridScreenName>(gridNameValue, out var gridName) ||
            !Enum.IsDefined(gridName))
            throw new ArgumentException($"Unsupported gridName: {gridNameValue}");
        var maxNumToGet = RequiredInt(settings, "maxNumToGet");
        if (maxNumToGet < 1)
            throw new ArgumentOutOfRangeException(
                "maxNumToGet", maxNumToGet, "maxNumToGet must be positive.");
        var config = new GetGridIconsConfig
        {
            GridName = gridName,
            StarAsSuffix = RequiredBool(settings, "starAsSuffix"),
            LvAsSuffix = RequiredBool(settings, "lvAsSuffix"),
            MaxNumToGet = maxNumToGet,
        };
        lock (_lock)
        {
            SaveConfig("getGridIconsConfig", config);
            return Describe(config);
        }
    }

    private object SaveAutoRedeemCode(JObject settings)
    {
        lock (_lock)
        {
            var root = LoadRoot();
            var config = LoadConfig<AutoRedeemCodeConfig>(root, "autoRedeemCodeConfig");
            config.ClipboardListenerEnabled = RequiredBool(settings, "clipboardListenerEnabled");
            SaveConfig("autoRedeemCodeConfig", config);
            return Describe(config);
        }
    }

    private object SaveAutoGeniusInvokation(JObject settings)
    {
        var strategyName = RequiredString(settings, "strategyName");
        if (strategyName.Length > 0 &&
            !TcgStrategyOptions().Contains(strategyName, StringComparer.Ordinal))
            throw new ArgumentException($"Unknown AutoGeniusInvokation strategy: {strategyName}");
        var sleepDelay = RequiredInt(settings, "sleepDelay");
        if (sleepDelay is < 0 or > 5000)
            throw new ArgumentOutOfRangeException(
                "sleepDelay", sleepDelay, "sleepDelay must be between 0 and 5000.");
        lock (_lock)
        {
            var config = LoadConfig<AutoGeniusInvokationConfig>(
                LoadRoot(), "autoGeniusInvokationConfig");
            config.StrategyName = strategyName;
            config.SleepDelay = sleepDelay;
            SaveConfig("autoGeniusInvokationConfig", config);
            return Describe(config);
        }
    }

    private object SaveAutoCook(JObject settings)
    {
        var interval = settings.Value<int?>("checkIntervalMs")
                       ?? throw new ArgumentException("checkIntervalMs is required.");
        if (interval is < 1 or > 1000)
            throw new ArgumentOutOfRangeException(
                "checkIntervalMs", interval, "checkIntervalMs must be between 1 and 1000.");
        var stopWhenDetected = settings.Value<bool?>("stopTaskWhenRecoverButtonDetected")
                               ?? throw new ArgumentException(
                                   "stopTaskWhenRecoverButtonDetected is required.");

        lock (_lock)
        {
            var root = LoadRoot();
            var config = new AutoCookConfig
            {
                CheckIntervalMs = interval,
                StopTaskWhenRecoverButtonDetected = stopWhenDetected,
            };
            root["autoCookConfig"] = JsonSerializer.SerializeToNode(config, ConfigJson.Options);
            SaveRoot(root);
            return Describe(config);
        }
    }

    private object SaveAutoFishing(JObject settings)
    {
        var autoThrowRodTimeOut = RequiredInt(settings, "autoThrowRodTimeOut");
        if (autoThrowRodTimeOut is < 5 or > 60)
            throw new ArgumentOutOfRangeException(nameof(autoThrowRodTimeOut),
                autoThrowRodTimeOut, "autoThrowRodTimeOut must be between 5 and 60.");
        var wholeProcessTimeoutSeconds = RequiredInt(settings, "wholeProcessTimeoutSeconds");
        if (wholeProcessTimeoutSeconds is < 0 or > 1800)
            throw new ArgumentOutOfRangeException(nameof(wholeProcessTimeoutSeconds),
                wholeProcessTimeoutSeconds,
                "wholeProcessTimeoutSeconds must be between 0 and 1800.");
        var policyName = RequiredString(settings, "fishingTimePolicy");
        if (!Enum.TryParse<FishingTimePolicy>(policyName, out var fishingTimePolicy) ||
            !Enum.IsDefined(fishingTimePolicy))
            throw new ArgumentException($"Unsupported fishingTimePolicy: {policyName}");
        var saveScreenshotOnKeyTick = RequiredBool(settings, "saveScreenshotOnKeyTick");

        lock (_lock)
        {
            var root = LoadRoot();
            var config = LoadConfig<AutoFishingConfig>(root, "autoFishingConfig");
            config.AutoThrowRodTimeOut = autoThrowRodTimeOut;
            config.WholeProcessTimeoutSeconds = wholeProcessTimeoutSeconds;
            config.FishingTimePolicy = fishingTimePolicy;
            AutoFishingSaveScreenshotOnKeyTick = saveScreenshotOnKeyTick;
            root["autoFishingConfig"] = JsonSerializer.SerializeToNode(config, ConfigJson.Options);
            SaveRoot(root);
            _autoFishingConfigUpdated?.Invoke(config);
            return Describe(config, root);
        }
    }

    private object SaveAutoWood(JObject settings)
    {
        var roundNum = RequiredInt(settings, "roundNum");
        var dailyMaxCount = RequiredInt(settings, "dailyMaxCount");
        var config = new AutoWoodConfig
        {
            UseWonderlandRefresh = RequiredBool(settings, "useWonderlandRefresh"),
            WoodCountOcrEnabled = RequiredBool(settings, "woodCountOcrEnabled"),
            AfterZSleepDelay = RequiredInt(settings, "afterZSleepDelay"),
        };
        lock (_lock)
        {
            AutoWoodRoundNum = roundNum;
            AutoWoodDailyMaxCount = dailyMaxCount;
            SaveConfig("autoWoodConfig", config);
            return Describe(config);
        }
    }

    private object SaveAutoMusicGame(JObject settings, string name)
    {
        var musicLevel = RequiredString(settings, "musicLevel");
        if (!MusicLevels.Contains(musicLevel, StringComparer.Ordinal))
            throw new ArgumentException($"Unsupported musicLevel: {musicLevel}");
        var config = new AutoMusicGameConfig
        {
            MustCanorusLevel = RequiredBool(settings, "mustCanorusLevel"),
            MusicLevel = musicLevel,
        };
        lock (_lock)
        {
            SaveConfig("autoMusicGameConfig", config);
            return Describe(config, name);
        }
    }

    private object SaveAutoBoss(JObject settings)
    {
        var bossName = RequiredString(settings, "bossName");
        if (!string.IsNullOrEmpty(bossName) && !AutoBossData.IsSupportedBoss(bossName))
            throw new ArgumentException($"Unsupported bossName: {bossName}");
        var strategyName = RequiredString(settings, "strategyName");
        if (!StrategyOptions().Contains(strategyName, StringComparer.Ordinal))
            throw new ArgumentException($"Unknown AutoFight strategy: {strategyName}");
        var timeout = RequiredInt(settings, "timeout");
        if (timeout is < 1 or > 3600)
            throw new ArgumentOutOfRangeException(nameof(timeout), timeout,
                "timeout must be between 1 and 3600 seconds.");
        var config = new AutoBossConfig
        {
            BossName = bossName,
            StrategyName = strategyName,
            TeamName = RequiredString(settings, "teamName"),
            SpecifyRunCount = RequiredBool(settings, "specifyRunCount"),
            RunCount = Math.Max(1, RequiredInt(settings, "runCount")),
            UseTransientResin = RequiredBool(settings, "useTransientResin"),
            UseFragileResin = RequiredBool(settings, "useFragileResin"),
            ReturnToStatueAfterEachRound = RequiredBool(
                settings, "returnToStatueAfterEachRound"),
            RewardRecognitionEnabled = RequiredBool(settings, "rewardRecognitionEnabled"),
            ReviveRetryCount = Math.Max(0, RequiredInt(settings, "reviveRetryCount")),
            Timeout = timeout,
        };
        if (!config.SpecifyRunCount)
        {
            config.UseTransientResin = false;
            config.UseFragileResin = false;
        }
        lock (_lock)
        {
            SaveConfig("autoBossConfig", config);
            return Describe(config);
        }
    }

    private object SaveAutoFight(JObject settings)
    {
        var strategyName = RequiredString(settings, "strategyName");
        if (!StrategyOptions().Contains(strategyName, StringComparer.Ordinal))
            throw new ArgumentException($"Unknown AutoFight strategy: {strategyName}");
        var guardianAvatar = RequiredString(settings, "guardianAvatar");
        if (guardianAvatar is not ("" or "1" or "2" or "3" or "4"))
            throw new ArgumentException($"Unsupported guardianAvatar: {guardianAvatar}");
        var rotaryFactor = RequiredInt(settings, "rotaryFactor");
        if (rotaryFactor is < 1 or > 13)
            throw new ArgumentOutOfRangeException("rotaryFactor", rotaryFactor,
                "rotaryFactor must be between 1 and 13.");
        var pickDropsSeconds = NonNegative(settings, "pickDropsAfterFightSeconds");
        var timeout = RequiredInt(settings, "timeout");
        if (timeout < 1)
            throw new ArgumentOutOfRangeException("timeout", timeout, "timeout must be positive.");

        lock (_lock)
        {
            var root = LoadRoot();
            var config = LoadConfig<AutoFightConfig>(root, "autoFightConfig");
            config.StrategyName = strategyName;
            config.ActionSchedulerByCd = RequiredString(settings, "actionSchedulerByCd");
            config.FightFinishDetectEnabled = RequiredBool(settings, "fightFinishDetectEnabled");
            config.FinishDetectConfig.FastCheckEnabled = RequiredBool(settings, "fastCheckEnabled");
            config.FinishDetectConfig.FastCheckParams = RequiredString(settings, "fastCheckParams");
            config.FinishDetectConfig.RotateFindEnemyEnabled =
                RequiredBool(settings, "rotateFindEnemyEnabled");
            config.FinishDetectConfig.RotaryFactor = rotaryFactor;
            config.FinishDetectConfig.CheckBeforeBurst = RequiredBool(settings, "checkBeforeBurst");
            config.FinishDetectConfig.IsFirstCheck = RequiredBool(settings, "isFirstCheck");
            config.FinishDetectConfig.CheckEndDelay = RequiredString(settings, "checkEndDelay");
            config.FinishDetectConfig.BeforeDetectDelay = RequiredString(settings, "beforeDetectDelay");
            config.GuardianAvatar = guardianAvatar;
            config.GuardianCombatSkip = RequiredBool(settings, "guardianCombatSkip");
            config.BurstEnabled = RequiredBool(settings, "burstEnabled");
            config.GuardianAvatarHold = RequiredBool(settings, "guardianAvatarHold");
            config.PickDropsAfterFightEnabled = RequiredBool(settings, "pickDropsAfterFightEnabled");
            config.PickDropsAfterFightSeconds = pickDropsSeconds;
            config.KazuhaPickupEnabled = RequiredBool(settings, "kazuhaPickupEnabled");
            config.QinDoublePickUp = RequiredBool(settings, "qinDoublePickUp");
            config.ExpBasedPickupEnabled = RequiredBool(settings, "expBasedPickupEnabled");
            config.Timeout = timeout;
            config.SwimmingEnabled = RequiredBool(settings, "swimmingEnabled");
            root["autoFightConfig"] = JsonSerializer.SerializeToNode(config, ConfigJson.Options);
            SaveRoot(root);
            _autoFightConfigUpdated?.Invoke(config);
            return Describe(config);
        }
    }

    private object SaveAutoDomain(JObject settings)
    {
        var strategyName = RequiredString(settings, "strategyName");
        if (!StrategyOptions().Contains(strategyName, StringComparer.Ordinal))
            throw new ArgumentException($"Unknown AutoFight strategy: {strategyName}");
        var domainName = RequiredString(settings, "domainName");
        if (!string.IsNullOrEmpty(domainName) &&
            !DomainOptions().Contains(domainName, StringComparer.Ordinal))
            throw new ArgumentException($"Unknown domainName: {domainName}");
        var artifactStar = RequiredString(settings, "maxArtifactStar");
        if (artifactStar is not ("1" or "2" or "3" or "4"))
            throw new ArgumentException($"Unsupported maxArtifactStar: {artifactStar}");

        lock (_lock)
        {
            var root = LoadRoot();
            var config = LoadConfig<AutoDomainConfig>(root, "autoDomainConfig");
            config.PartyName = RequiredString(settings, "partyName");
            config.DomainName = domainName;
            config.SpecifyResinUse = RequiredBool(settings, "specifyResinUse");
            config.OriginalResinUseCount = NonNegative(settings, "originalResinUseCount");
            if (settings["originalResin20UseCount"] is not null) config.OriginalResin20UseCount = NonNegative(settings, "originalResin20UseCount");
            if (settings["originalResin40UseCount"] is not null) config.OriginalResin40UseCount = NonNegative(settings, "originalResin40UseCount");

            config.CondensedResinUseCount = NonNegative(settings, "condensedResinUseCount");
            config.TransientResinUseCount = NonNegative(settings, "transientResinUseCount");
            config.FragileResinUseCount = NonNegative(settings, "fragileResinUseCount");
            config.AutoArtifactSalvage = RequiredBool(settings, "autoArtifactSalvage");
            config.FightEndDelay = RequiredDouble(settings, "fightEndDelay");
            config.ShortMovement = RequiredBool(settings, "shortMovement");
            config.WalkToF = RequiredBool(settings, "walkToF");
            config.LeftRightMoveTimes = RequiredInt(settings, "leftRightMoveTimes");
            config.AutoEat = RequiredBool(settings, "autoEat");
            config.RewardRecognitionEnabled = RequiredBool(settings, "rewardRecognitionEnabled");
            config.ReviveRetryCount = RequiredInt(settings, "reviveRetryCount");
            if (settings["trainingGuideCalculateRunsEnabled"] is not null) config.TrainingGuideCalculateRunsEnabled = settings.Value<bool>("trainingGuideCalculateRunsEnabled");
            if (settings["trainingGuideRunPreference"] is not null) config.TrainingGuideRunPreference = settings.Value<int>("trainingGuideRunPreference");
            if (settings["trainingGuideCraftingBonusReservePercent"] is not null) config.TrainingGuideCraftingBonusReservePercent = settings.Value<int>("trainingGuideCraftingBonusReservePercent");
            if (settings["trainingGuideRewardRecognitionEnabled"] is not null) config.TrainingGuideRewardRecognitionEnabled = settings.Value<bool>("trainingGuideRewardRecognitionEnabled");
            if (settings["trainingGuideRewardFailureBudgetEnabled"] is not null) config.TrainingGuideRewardFailureBudgetEnabled = settings.Value<bool>("trainingGuideRewardFailureBudgetEnabled");
            if (settings["trainingGuideDiagnosticsEnabled"] is not null) config.TrainingGuideDiagnosticsEnabled = settings.Value<bool>("trainingGuideDiagnosticsEnabled");
            if (settings["trainingGuideLowARAdaptationEnabled"] is not null) config.TrainingGuideLowARAdaptationEnabled = settings.Value<bool>("trainingGuideLowARAdaptationEnabled");
            if (settings["trainingGuideFallbackDomainName"] is not null) config.TrainingGuideFallbackDomainName = settings.Value<string>("trainingGuideFallbackDomainName") ?? string.Empty;
            if (settings["trainingGuideFallbackSundaySelectedValue"] is not null) config.TrainingGuideFallbackSundaySelectedValue = settings.Value<string>("trainingGuideFallbackSundaySelectedValue") ?? string.Empty;
            if (!string.IsNullOrEmpty(config.TrainingGuideFallbackDomainName) &&
                (config.TrainingGuideFallbackDomainName == AutoDomainTask.TrainingGuideOption ||
                 !DomainOptions().Contains(config.TrainingGuideFallbackDomainName, StringComparer.Ordinal)))
                throw new ArgumentException("Unknown training guide fallback domain.");
            if (config.TrainingGuideFallbackSundaySelectedValue is not ("" or "1" or "2" or "3"))
                throw new ArgumentException("Unsupported training guide reward selection.");


            var fightConfig = LoadConfig<AutoFightConfig>(root, "autoFightConfig");
            fightConfig.StrategyName = strategyName;
            var artifactConfig = LoadConfig<AutoArtifactSalvageConfig>(
                root, "autoArtifactSalvageConfig");
            artifactConfig.MaxArtifactStar = artifactStar;
            root["autoDomainConfig"] = JsonSerializer.SerializeToNode(config, ConfigJson.Options);
            root["autoFightConfig"] = JsonSerializer.SerializeToNode(fightConfig, ConfigJson.Options);
            root["autoArtifactSalvageConfig"] = JsonSerializer.SerializeToNode(
                artifactConfig, ConfigJson.Options);
            SaveRoot(root);
            _autoFightConfigUpdated?.Invoke(fightConfig);
            return Describe(config, fightConfig, artifactConfig);
        }
    }

    private object SaveAutoArtifactSalvage(JObject settings)
    {
        var maxArtifactStar = RequiredString(settings, "maxArtifactStar");
        if (maxArtifactStar is not ("1" or "2" or "3" or "4"))
            throw new ArgumentException($"Unsupported maxArtifactStar: {maxArtifactStar}");
        var maxNumToCheck = RequiredInt(settings, "maxNumToCheck");
        if (maxNumToCheck < 1)
            throw new ArgumentOutOfRangeException(
                "maxNumToCheck", maxNumToCheck, "maxNumToCheck must be positive.");
        var policyName = RequiredString(settings, "recognitionFailurePolicy");
        if (!Enum.TryParse<RecognitionFailurePolicy>(policyName, out var policy) ||
            !Enum.IsDefined(policy))
            throw new ArgumentException($"Unsupported recognitionFailurePolicy: {policyName}");

        lock (_lock)
        {
            var root = LoadRoot();
            var config = LoadConfig<AutoArtifactSalvageConfig>(
                root, "autoArtifactSalvageConfig");
            config.JavaScript = RequiredString(settings, "javaScript");
            config.ArtifactSetFilter = RequiredString(settings, "artifactSetFilter");
            config.MaxArtifactStar = maxArtifactStar;
            config.MaxNumToCheck = maxNumToCheck;
            config.RecognitionFailurePolicy = policy;
            root["autoArtifactSalvageConfig"] = JsonSerializer.SerializeToNode(
                config, ConfigJson.Options);
            SaveRoot(root);
            return Describe(config);
        }
    }

    private object SaveAutoLeyLineOutcrop(JObject settings)
    {
        var leyLineOutcropType = RequiredString(settings, "leyLineOutcropType");
        if (!LeyLineOutcropTypes.Contains(leyLineOutcropType, StringComparer.Ordinal))
            throw new ArgumentException($"Unsupported leyLineOutcropType: {leyLineOutcropType}");
        var country = RequiredString(settings, "country");
        if (!LeyLineOutcropCountries.Contains(country, StringComparer.Ordinal))
            throw new ArgumentException($"Unsupported country: {country}");
        var strategyName = RequiredString(settings, "strategyName");
        if (!string.IsNullOrEmpty(strategyName) &&
            !StrategyOptions().Contains(strategyName, StringComparer.Ordinal))
            throw new ArgumentException($"Unknown AutoFight strategy: {strategyName}");
        var seekEnemyRotaryFactor = RequiredInt(settings, "seekEnemyRotaryFactor");
        if (seekEnemyRotaryFactor is < 1 or > 13)
            throw new ArgumentOutOfRangeException(nameof(seekEnemyRotaryFactor));
        var seekEnemyIntervalSeconds = RequiredInt(settings, "seekEnemyIntervalSeconds");
        if (seekEnemyIntervalSeconds is < 1 or > 60)
            throw new ArgumentOutOfRangeException(nameof(seekEnemyIntervalSeconds));
        var scanDropsAfterRewardSeconds = RequiredInt(settings, "scanDropsAfterRewardSeconds");
        if (scanDropsAfterRewardSeconds is < 0 or > 60)
            throw new ArgumentOutOfRangeException(nameof(scanDropsAfterRewardSeconds));
        var count = RequiredInt(settings, "count");
        if (count is < 1 or > 999)
            throw new ArgumentOutOfRangeException(nameof(count));
        var timeout = RequiredInt(settings, "timeout");
        if (timeout is < 1 or > 9999)
            throw new ArgumentOutOfRangeException(nameof(timeout));

        lock (_lock)
        {
            var root = LoadRoot();
            var config = LoadConfig<AutoLeyLineOutcropConfig>(
                root, "autoLeyLineOutcropConfig");
            config.LeyLineOutcropType = leyLineOutcropType;
            config.Country = country;
            config.FightConfig ??= new AutoLeyLineOutcropFightConfig();
            config.FightConfig.StrategyName = strategyName;
            config.FightConfig.ActionSchedulerByCd =
                RequiredString(settings, "actionSchedulerByCd");
            config.FightConfig.SeekEnemyEnabled = RequiredBool(settings, "seekEnemyEnabled");
            config.FightConfig.SeekEnemyRotaryFactor = seekEnemyRotaryFactor;
            config.FightConfig.SeekEnemyIntervalSeconds = seekEnemyIntervalSeconds;
            config.FightConfig.KazuhaPickupEnabled =
                RequiredBool(settings, "kazuhaPickupEnabled");
            config.FightConfig.QinDoublePickUp = RequiredBool(settings, "qinDoublePickUp");
            config.ScanDropsAfterRewardEnabled =
                RequiredBool(settings, "scanDropsAfterRewardEnabled");
            config.ScanDropsAfterRewardSeconds = scanDropsAfterRewardSeconds;
            config.IsResinExhaustionMode = RequiredBool(settings, "isResinExhaustionMode");
            config.OpenModeCountMin = RequiredBool(settings, "openModeCountMin");
            config.Count = count;
            config.UseTransientResin = RequiredBool(settings, "useTransientResin");
            config.UseFragileResin = RequiredBool(settings, "useFragileResin");
            config.Team = RequiredString(settings, "team");
            config.FriendshipTeam = RequiredString(settings, "friendshipTeam");
            config.Timeout = timeout;
            config.FightConfig.Timeout = timeout;
            root["autoLeyLineOutcropConfig"] =
                JsonSerializer.SerializeToNode(config, ConfigJson.Options);
            SaveRoot(root);
            return Describe(config);
        }
    }

    private object SaveAutoStygianOnslaught(JObject settings)
    {
        var strategyName = RequiredString(settings, "strategyName");
        if (!string.IsNullOrEmpty(strategyName) &&
            !StrategyOptions().Contains(strategyName, StringComparer.Ordinal))
            throw new ArgumentException($"Unknown AutoFight strategy: {strategyName}");
        var bossNum = RequiredInt(settings, "bossNum");
        if (bossNum is < 1 or > 3)
            throw new ArgumentOutOfRangeException(nameof(bossNum));
        var originalResinUseCount = NonNegative(settings, "originalResinUseCount");
        var condensedResinUseCount = NonNegative(settings, "condensedResinUseCount");
        var transientResinUseCount = NonNegative(settings, "transientResinUseCount");
        var fragileResinUseCount = NonNegative(settings, "fragileResinUseCount");
        var maxArtifactStar = RequiredString(settings, "maxArtifactStar");
        if (ParseArtifactStar(maxArtifactStar).ToString() != maxArtifactStar)
            throw new ArgumentException($"Unsupported maxArtifactStar: {maxArtifactStar}");

        lock (_lock)
        {
            var root = LoadRoot();
            var config = LoadConfig<AutoStygianOnslaughtConfig>(
                root, "autoStygianOnslaughtConfig");
            config.StrategyName = strategyName;
            config.BossNum = bossNum;
            config.FightTeamName = RequiredString(settings, "fightTeamName");
            config.SpecifyResinUse = RequiredBool(settings, "specifyResinUse");
            config.OriginalResinUseCount = originalResinUseCount;
            config.CondensedResinUseCount = condensedResinUseCount;
            config.TransientResinUseCount = transientResinUseCount;
            config.FragileResinUseCount = fragileResinUseCount;
            config.AutoArtifactSalvage = RequiredBool(settings, "autoArtifactSalvage");

            var artifact = LoadConfig<AutoArtifactSalvageConfig>(
                root, "autoArtifactSalvageConfig");
            artifact.MaxArtifactStar = maxArtifactStar;
            root["autoStygianOnslaughtConfig"] =
                JsonSerializer.SerializeToNode(config, ConfigJson.Options);
            root["autoArtifactSalvageConfig"] =
                JsonSerializer.SerializeToNode(artifact, ConfigJson.Options);
            SaveRoot(root);
            return Describe(config, artifact);
        }
    }

    private static object Describe(AutoCookConfig config) => new
    {
        name = "AutoCook",
        checkIntervalMs = config.CheckIntervalMs,
        stopTaskWhenRecoverButtonDetected = config.StopTaskWhenRecoverButtonDetected,
    };

    private object Describe(AutoFishingConfig config, JsonObject root) => new
    {
        name = "AutoFishing",
        autoThrowRodTimeOut = config.AutoThrowRodTimeOut,
        wholeProcessTimeoutSeconds = config.WholeProcessTimeoutSeconds,
        fishingTimePolicy = config.FishingTimePolicy.ToString(),
        fishingTimePolicyOptions = new[]
        {
            new { value = FishingTimePolicy.All.ToString(), displayName = "全天" },
            new { value = FishingTimePolicy.Daytime.ToString(), displayName = "白天" },
            new { value = FishingTimePolicy.Nighttime.ToString(), displayName = "夜晚" },
            new { value = FishingTimePolicy.DontChange.ToString(), displayName = "不调" },
        },
        screenshotEnabled = CommonSettingsCatalog.ScreenshotEnabled(root),
        saveScreenshotOnKeyTick =
            CommonSettingsCatalog.ScreenshotEnabled(root) &&
            AutoFishingSaveScreenshotOnKeyTick,
    };

    private object Describe(AutoWoodConfig config) => new
    {
        name = "AutoWood",
        roundNum = AutoWoodRoundNum,
        dailyMaxCount = AutoWoodDailyMaxCount,
        useWonderlandRefresh = config.UseWonderlandRefresh,
        woodCountOcrEnabled = config.WoodCountOcrEnabled,
        afterZSleepDelay = config.AfterZSleepDelay,
    };

    private static readonly string[] MusicLevels = ["传说", "大师", "困难", "普通", "所有"];

    private object Describe(AutoGeniusInvokationConfig config) => new
    {
        name = "AutoGeniusInvokation",
        strategyName = config.StrategyName,
        strategyOptions = TcgStrategyOptions(),
        sleepDelay = config.SleepDelay,
    };

    private static object Describe(AutoMusicGameConfig config, string name) => new
    {
        name,
        mustCanorusLevel = config.MustCanorusLevel,
        musicLevel = string.IsNullOrEmpty(config.MusicLevel) ? MusicLevels[0] : config.MusicLevel,
        musicLevelOptions = MusicLevels,
    };

    private static object Describe(AutoRedeemCodeConfig config) => new
    {
        name = "AutoRedeemCode",
        clipboardListenerEnabled = config.ClipboardListenerEnabled,
    };

    private static object Describe(GetGridIconsConfig config) => new
    {
        name = "GetGridIcons",
        gridName = config.GridName.ToString(),
        gridNameOptions = Enum.GetValues<GridScreenName>().Select(value => new
        {
            value = value.ToString(),
            displayName = value.GetDescription(),
        }).ToArray(),
        starAsSuffix = config.StarAsSuffix,
        lvAsSuffix = config.LvAsSuffix,
        maxNumToGet = config.MaxNumToGet,
    };

    private object Describe(AutoBossConfig config) => new
    {
        name = "AutoBoss",
        bossName = config.BossName,
        bossOptions = AutoBossData.SupportedBossNames,
        strategyName = config.StrategyName,
        strategyOptions = StrategyOptions(),
        teamName = config.TeamName,
        specifyRunCount = config.SpecifyRunCount,
        runCount = config.RunCount,
        useTransientResin = config.UseTransientResin,
        useFragileResin = config.UseFragileResin,
        returnToStatueAfterEachRound = config.ReturnToStatueAfterEachRound,
        rewardRecognitionEnabled = config.RewardRecognitionEnabled,
        reviveRetryCount = config.ReviveRetryCount,
        timeout = config.Timeout,
    };

    private object Describe(AutoFightConfig config) => new
    {
        name = "AutoFight",
        strategyName = config.StrategyName,
        strategyOptions = StrategyOptions(),
        actionSchedulerByCd = config.ActionSchedulerByCd,
        fightFinishDetectEnabled = config.FightFinishDetectEnabled,
        fastCheckEnabled = config.FinishDetectConfig.FastCheckEnabled,
        fastCheckParams = config.FinishDetectConfig.FastCheckParams,
        rotateFindEnemyEnabled = config.FinishDetectConfig.RotateFindEnemyEnabled,
        rotaryFactor = config.FinishDetectConfig.RotaryFactor,
        checkBeforeBurst = config.FinishDetectConfig.CheckBeforeBurst,
        isFirstCheck = config.FinishDetectConfig.IsFirstCheck,
        checkEndDelay = config.FinishDetectConfig.CheckEndDelay,
        beforeDetectDelay = config.FinishDetectConfig.BeforeDetectDelay,
        guardianAvatar = config.GuardianAvatar,
        guardianAvatarOptions = new[] { "", "1", "2", "3", "4" },
        guardianCombatSkip = config.GuardianCombatSkip,
        burstEnabled = config.BurstEnabled,
        guardianAvatarHold = config.GuardianAvatarHold,
        pickDropsAfterFightEnabled = config.PickDropsAfterFightEnabled,
        pickDropsAfterFightSeconds = config.PickDropsAfterFightSeconds,
        kazuhaPickupEnabled = config.KazuhaPickupEnabled,
        qinDoublePickUp = config.QinDoublePickUp,
        expBasedPickupEnabled = config.ExpBasedPickupEnabled,
        timeout = config.Timeout,
        swimmingEnabled = config.SwimmingEnabled,
    };

    private object Describe(
        AutoDomainConfig config, AutoFightConfig fightConfig,
        AutoArtifactSalvageConfig artifactConfig) => new
    {
        name = "AutoDomain",
        strategyName = fightConfig.StrategyName,
        strategyOptions = StrategyOptions(),
        partyName = config.PartyName,
        domainName = config.DomainName,
        domainOptions = DomainOptions(),
        specifyResinUse = config.SpecifyResinUse,
        originalResinUseCount = config.OriginalResinUseCount,
        condensedResinUseCount = config.CondensedResinUseCount,
        transientResinUseCount = config.TransientResinUseCount,
        fragileResinUseCount = config.FragileResinUseCount,
        autoArtifactSalvage = config.AutoArtifactSalvage,
        maxArtifactStar = artifactConfig.MaxArtifactStar,
        maxArtifactStarOptions = new[] { "4", "3", "2", "1" },
        fightEndDelay = config.FightEndDelay,
        shortMovement = config.ShortMovement,
        walkToF = config.WalkToF,
        leftRightMoveTimes = config.LeftRightMoveTimes,
        autoEat = config.AutoEat,
        rewardRecognitionEnabled = config.RewardRecognitionEnabled,
        reviveRetryCount = config.ReviveRetryCount,
        trainingGuideCalculateRunsEnabled = config.TrainingGuideCalculateRunsEnabled,
        trainingGuideRunPreference = config.TrainingGuideRunPreference,
        trainingGuideCraftingBonusReservePercent = config.TrainingGuideCraftingBonusReservePercent,
        trainingGuideRewardRecognitionEnabled = config.TrainingGuideRewardRecognitionEnabled,
        trainingGuideRewardFailureBudgetEnabled = config.TrainingGuideRewardFailureBudgetEnabled,
        trainingGuideDiagnosticsEnabled = config.TrainingGuideDiagnosticsEnabled,
        trainingGuideLowARAdaptationEnabled = config.TrainingGuideLowARAdaptationEnabled,
        trainingGuideFallbackDomainName = config.TrainingGuideFallbackDomainName,
        trainingGuideFallbackSundaySelectedValue = config.TrainingGuideFallbackSundaySelectedValue,
        originalResin20UseCount = config.OriginalResin20UseCount,
        originalResin40UseCount = config.OriginalResin40UseCount,
    };

    private static object Describe(AutoArtifactSalvageConfig config) => new
    {
        name = "AutoArtifactSalvage",
        javaScript = config.JavaScript,
        artifactSetFilter = config.ArtifactSetFilter,
        maxArtifactStar = config.MaxArtifactStar,
        maxArtifactStarOptions = new[] { "4", "3", "2", "1" },
        maxNumToCheck = config.MaxNumToCheck,
        recognitionFailurePolicy = config.RecognitionFailurePolicy.ToString(),
        recognitionFailurePolicyOptions = new[]
        {
            new { value = RecognitionFailurePolicy.Skip.ToString(), displayName = "跳过" },
            new { value = RecognitionFailurePolicy.Abort.ToString(), displayName = "终止" },
        },
    };

    private object Describe(
        AutoStygianOnslaughtConfig config, AutoArtifactSalvageConfig artifactConfig) => new
    {
        name = "AutoStygianOnslaught",
        strategyName = config.StrategyName,
        strategyOptions = StrategyOptions(),
        bossNum = config.BossNum,
        bossNumOptions = new[] { 1, 2, 3 },
        fightTeamName = config.FightTeamName,
        specifyResinUse = config.SpecifyResinUse,
        originalResinUseCount = config.OriginalResinUseCount,
        condensedResinUseCount = config.CondensedResinUseCount,
        transientResinUseCount = config.TransientResinUseCount,
        fragileResinUseCount = config.FragileResinUseCount,
        autoArtifactSalvage = config.AutoArtifactSalvage,
        maxArtifactStar = artifactConfig.MaxArtifactStar,
        maxArtifactStarOptions = new[] { "4", "3", "2", "1" },
    };

    private static readonly string[] LeyLineOutcropTypes = ["启示之花", "藏金之花"];
    private static readonly string[] LeyLineOutcropCountries =
        ["蒙德", "璃月", "稻妻", "须弥", "枫丹", "纳塔", "挪德卡莱"];

    private object DescribeAutoLeyLineOutcrop(JsonObject root)
    {
        var config = LoadConfig<AutoLeyLineOutcropConfig>(
            root, "autoLeyLineOutcropConfig");
        if (NormalizeLeyLineOutcropType(config))
        {
            root["autoLeyLineOutcropConfig"] =
                JsonSerializer.SerializeToNode(config, ConfigJson.Options);
            SaveRoot(root);
        }
        return Describe(config);
    }

    private static bool NormalizeLeyLineOutcropType(AutoLeyLineOutcropConfig config)
    {
        var normalized = config.LeyLineOutcropType switch
        {
            "蓝花（经验书）" => "启示之花",
            "黄花（摩拉）" => "藏金之花",
            var value when LeyLineOutcropTypes.Contains(value, StringComparer.Ordinal) => value,
            _ => LeyLineOutcropTypes[0],
        };
        if (config.LeyLineOutcropType == normalized) return false;
        config.LeyLineOutcropType = normalized;
        return true;
    }

    private object Describe(AutoLeyLineOutcropConfig config)
    {
        var fightConfig = config.FightConfig ?? new AutoLeyLineOutcropFightConfig();
        return new
        {
            name = "AutoLeyLineOutcrop",
            leyLineOutcropType = config.LeyLineOutcropType,
            leyLineOutcropTypeOptions = LeyLineOutcropTypes,
            country = config.Country,
            countryOptions = LeyLineOutcropCountries,
            strategyName = fightConfig.StrategyName,
            strategyOptions = StrategyOptions(),
            actionSchedulerByCd = fightConfig.ActionSchedulerByCd,
            seekEnemyEnabled = fightConfig.SeekEnemyEnabled,
            seekEnemyRotaryFactor = fightConfig.SeekEnemyRotaryFactor,
            seekEnemyIntervalSeconds = fightConfig.SeekEnemyIntervalSeconds,
            kazuhaPickupEnabled = fightConfig.KazuhaPickupEnabled,
            qinDoublePickUp = fightConfig.QinDoublePickUp,
            scanDropsAfterRewardEnabled = config.ScanDropsAfterRewardEnabled,
            scanDropsAfterRewardSeconds = config.ScanDropsAfterRewardSeconds,
            isResinExhaustionMode = config.IsResinExhaustionMode,
            openModeCountMin = config.OpenModeCountMin,
            count = config.Count,
            useTransientResin = config.UseTransientResin,
            useFragileResin = config.UseFragileResin,
            team = config.Team,
            friendshipTeam = config.FriendshipTeam,
            timeout = fightConfig.Timeout > 0 ? fightConfig.Timeout : config.Timeout,
        };
    }

    private static string[] DomainOptions() =>
        MapLazyAssets.Get().DomainNameList.Append(AutoDomainTask.TrainingGuideOption).ToArray();

    private string[] StrategyOptions()
    {
        var folder = Path.Combine(layout.UserPath, "AutoFight");
        Directory.CreateDirectory(folder);
        return
        [
            "根据队伍自动选择",
            AutoFightParam.ComboStrategyName,
            .. Directory.EnumerateFiles(folder, "*.*", SearchOption.AllDirectories)
                .Where(path => path.EndsWith(".txt", StringComparison.OrdinalIgnoreCase) ||
                               path.EndsWith(".json", StringComparison.OrdinalIgnoreCase))
                .Select(path => Path.ChangeExtension(Path.GetRelativePath(folder, path), null))
                .Order(StringComparer.Ordinal),
        ];
    }

    private string[] TcgStrategyOptions()
    {
        var folder = Path.Combine(layout.UserPath, "AutoGeniusInvokation");
        Directory.CreateDirectory(folder);
        return Directory.EnumerateFiles(folder, "*.txt", SearchOption.TopDirectoryOnly)
            .Select(path => Path.GetFileNameWithoutExtension(path))
            .Order(StringComparer.Ordinal)
            .ToArray();
    }

    private static T LoadConfig<T>(JsonObject root, string propertyName) where T : class, new() =>
        root[propertyName]?.Deserialize<T>(ConfigJson.Options) ?? new T();

    private void SaveConfig<T>(string propertyName, T config)
    {
        var root = LoadRoot();
        root[propertyName] = JsonSerializer.SerializeToNode(config, ConfigJson.Options);
        SaveRoot(root);
    }

    private static int RequiredInt(JObject settings, string name) =>
        settings.Value<int?>(name) ?? throw new ArgumentException($"{name} is required.");

    private static bool RequiredBool(JObject settings, string name) =>
        settings.Value<bool?>(name) ?? throw new ArgumentException($"{name} is required.");

    private static string RequiredString(JObject settings, string name) =>
        settings.Value<string>(name) ?? throw new ArgumentException($"{name} is required.");

    private static double RequiredDouble(JObject settings, string name) =>
        settings.Value<double?>(name) ?? throw new ArgumentException($"{name} is required.");

    private static int NonNegative(JObject settings, string name)
    {
        var value = RequiredInt(settings, name);
        return value >= 0 ? value : throw new ArgumentOutOfRangeException(name);
    }

    private static int ParseArtifactStar(string? value) =>
        int.TryParse(value, out var star) && star is >= 1 and <= 4 ? star : 4;

    private static CapabilityUnavailableException Unavailable(string name) => new(
        $"solo task settings '{name}' are not composed in the macOS Core yet.");

    private JsonObject LoadRoot()
    {
        var path = Path.Combine(layout.UserPath, "config.json");
        if (!File.Exists(path)) return [];
        return JsonNode.Parse(File.ReadAllText(path), documentOptions: new JsonDocumentOptions
        {
            AllowTrailingCommas = true,
            CommentHandling = JsonCommentHandling.Skip,
        }) as JsonObject ?? throw new InvalidDataException("User/config.json root must be an object.");
    }

    private void SaveRoot(JsonObject root)
    {
        Directory.CreateDirectory(layout.UserPath);
        var path = Path.Combine(layout.UserPath, "config.json");
        var temporaryPath = path + ".tmp";
        File.WriteAllText(temporaryPath, root.ToJsonString(ConfigJson.Options));
        File.Move(temporaryPath, path, true);
    }
}
