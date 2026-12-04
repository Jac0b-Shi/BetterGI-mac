using BetterGenshinImpact.GameTask.Common;
using BetterGenshinImpact.Core.Abstractions.Recognition;
using BetterGenshinImpact.Core.Abstractions.Runtime;
using BetterGenshinImpact.Core.Config;
using BetterGenshinImpact.Core.Recognition;
using BetterGenshinImpact.Core.Script.Dependence.Model.TimerConfig;
using BetterGenshinImpact.GameTask.AutoPick.Assets;
using BetterGenshinImpact.GameTask.Model;
using BetterGenshinImpact.Helpers;
using BetterGenshinImpact.Platform.Abstractions;
using Microsoft.Extensions.Logging;
using OpenCvSharp;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text.Json;
using System.Text.RegularExpressions;
using System.Threading;
using BetterGenshinImpact.GameTask.Model.Area;
// Newtonsoft.Json 与 System.Text.Json 都有 JsonSerializer，只引入需要的 JsonConvert
using JsonConvert = Newtonsoft.Json.JsonConvert;

namespace BetterGenshinImpact.GameTask.AutoPick;

public partial class AutoPickTrigger : ITaskTrigger
{
    private readonly ILogger<AutoPickTrigger> _logger;

    public string Name => "自动拾取";
    public bool IsEnabledByConfig => _configProvider.AutoPickConfig.Enabled;
    public int Priority => 30;
    public bool IsExclusive => false;

    private AutoPickAssets _autoPickAssets = null!;

    /// <summary>
    /// 黑名单模式的不拾取列表
    /// </summary>
    private HashSet<string> _blackList = [];

    /// <summary>
    /// 黑名单模式的不拾取列表(模糊匹配)
    /// </summary>
    private List<string> _fuzzyBlackList = [];

    /// <summary>
    /// 黑名单模式的拾取列表
    /// </summary>
    private HashSet<string> _whiteList = [];

    /// <summary>
    /// 白名单模式最终需要拾取的列表
    /// </summary>
    private HashSet<string> _whitelistModeFinalPickList = [];

    /// <summary>
    /// 白名单模式的不拾取列表，OCR 原文命中时不做模糊匹配
    /// </summary>
    private HashSet<string> _whitelistModeDoNotPickList = [];

    /// <summary>
    /// 白名单模式的 OCR 单字模糊匹配器，只包含准确名称在最终拾取列表中的规则
    /// </summary>
    private AutoPickFuzzyMatcher _whitelistFuzzyMatcher = AutoPickFuzzyMatcher.Empty;

    private RecognitionObject _pickRo = null!;

    // 外部配置
    private AutoPickExternalConfig? _externalConfig;
    private readonly IAutoPickRuntimeState _runtimeState;
    private readonly IAutoPickConfigProvider _configProvider;
    private readonly IInputBackend _inputBackend;
    private readonly ISystemInfo _systemInfo;
    private readonly IPaddleAutoPickTextRecognizer _paddleRecognizer;
    private readonly IYapAutoPickTextRecognizer _yapRecognizer;
    private readonly int _requiredStableInteractionFrames;

    /// <summary>
    /// 名单文件版本号。界面修改名单文件后递增，触发器下一次拾取时重读
    /// </summary>
    private static int _listVersion;

    /// <summary>
    /// 当前名单对应的缓存键，键不变就不重读文件
    /// </summary>
    private (AutoPickMode Mode, bool BlacklistModePickEnabled, bool WhitelistModeDoNotPickEnabled, int Version)? _loadedListKey;

    /// <summary>
    /// 名单文件被界面修改后调用，下一次拾取时重读
    /// </summary>
    public static void ReloadLists()
    {
        Interlocked.Increment(ref _listVersion);
    }

    private int StopCount => _runtimeState.StopCount;

    /// <summary>
    /// Master constructor. All injected dependencies are required — no static fallback.
    /// </summary>
#if !BGI_PLATFORM_MAC
    public AutoPickTrigger() : this(null,
        App.GetService<IAutoPickRuntimeState>()!, App.GetService<IAutoPickConfigProvider>()!,
        App.GetService<IInputBackend>()!, TaskContext.Instance().SystemInfo, App.GetLogger<AutoPickTrigger>(),
        App.GetService<IPaddleAutoPickTextRecognizer>()!, App.GetService<IYapAutoPickTextRecognizer>()!) { }
#endif
    public AutoPickTrigger(
        AutoPickExternalConfig? config,
        IAutoPickRuntimeState runtimeState,
        IAutoPickConfigProvider configProvider,
        IInputBackend inputBackend,
        ISystemInfo systemInfo,
        ILogger<AutoPickTrigger> logger,
        IPaddleAutoPickTextRecognizer paddleRecognizer,
        IYapAutoPickTextRecognizer yapRecognizer,
        int requiredStableInteractionFrames = 2)
    {
        ArgumentNullException.ThrowIfNull(runtimeState);
        ArgumentNullException.ThrowIfNull(configProvider);
        ArgumentNullException.ThrowIfNull(inputBackend);
        ArgumentNullException.ThrowIfNull(systemInfo);
        ArgumentNullException.ThrowIfNull(logger);
        ArgumentNullException.ThrowIfNull(paddleRecognizer);
        ArgumentNullException.ThrowIfNull(yapRecognizer);
        ArgumentOutOfRangeException.ThrowIfLessThan(requiredStableInteractionFrames, 1);
        _externalConfig = config;
        _runtimeState = runtimeState;
        _configProvider = configProvider;
        _inputBackend = inputBackend;
        _systemInfo = systemInfo;
        _logger = logger;
        _paddleRecognizer = paddleRecognizer;
        _yapRecognizer = yapRecognizer;
        _requiredStableInteractionFrames = requiredStableInteractionFrames;
    }

    public void OnEnabled(object? options)
    {
        _externalConfig = options as AutoPickExternalConfig;
        _lastText = string.Empty;
        _prevClickFrameIndex = -1;
        EnsureLists(_configProvider.AutoPickConfig);
    }
    public void OnDisabled() { _externalConfig = null; _lastText = string.Empty; }
    public void Init() => OnEnabled(_externalConfig);



    private void EnsureLists(AutoPickConfig config)
    {
        var key = (config.Mode, config.BlacklistModePickEnabled, config.WhitelistModeDoNotPickEnabled, Volatile.Read(ref _listVersion));
        if (_loadedListKey == key)
        {
            return;
        }

        // 读取失败时也记下这个键，同一份配置只提示一次
        _loadedListKey = key;
        LoadLists(config);
    }

    private void LoadLists(AutoPickConfig config)
    {
        var blackList = new HashSet<string>();
        var fuzzyBlackList = new List<string>();
        var whiteList = new HashSet<string>();
        var whitelistModeFinalPickList = new HashSet<string>();
        var whitelistModeDoNotPickList = new HashSet<string>();
        var whitelistFuzzyMatcher = AutoPickFuzzyMatcher.Empty;

        if (config.Mode == AutoPickMode.Blacklist)
        {
            blackList = ReadJson(@"Assets\Config\Pick\default_pick_black_lists.json");
            blackList.UnionWith(ReadText(@"User\pick_black_lists.txt"));
            fuzzyBlackList = ReadTextList(@"User\pick_fuzzy_black_lists.txt");

            if (config.BlacklistModePickEnabled)
            {
                whiteList = ReadText(@"User\pick_white_lists.txt");
            }
        }
        else
        {
            whitelistModeFinalPickList = ReadJson(@"Assets\Config\Pick\default_pick_white_lists.json");
            whitelistModeFinalPickList.UnionWith(ReadText(@"User\pick_whitelist_mode_pick_lists.txt"));
            if (config.WhitelistModeDoNotPickEnabled)
            {
                whitelistModeDoNotPickList = ReadText(@"User\pick_whitelist_mode_do_not_pick_lists.txt");
                whitelistModeFinalPickList.ExceptWith(whitelistModeDoNotPickList);
            }

            // 模糊匹配规则必须在最终拾取列表确定后读取，用它过滤规则
            whitelistFuzzyMatcher = ReadFuzzyRules(@"Assets\Config\Pick\default_pick_fuzzy_white_lists.json", whitelistModeFinalPickList);
        }

        // 使用完整的新集合替换旧集合，防止关闭规则或切换模式后残留旧数据。
        _blackList = blackList;
        _fuzzyBlackList = fuzzyBlackList;
        _whiteList = whiteList;
        _whitelistModeFinalPickList = whitelistModeFinalPickList;
        _whitelistModeDoNotPickList = whitelistModeDoNotPickList;
        _whitelistFuzzyMatcher = whitelistFuzzyMatcher;
    }

    /// <summary>
    /// 读取白名单模式的模糊匹配规则（内部配置，键为匹配模式，值为准确名称），文件不存在时视为没有规则。
    /// 不合法的规则跳过并记录警告；准确名称不在最终拾取列表中的规则直接丢弃，使不拾取规则同样约束模糊匹配。
    /// </summary>
    /// <param name="jsonFilePath">规则文件的相对路径</param>
    /// <param name="finalPickList">白名单模式最终拾取列表</param>
    private AutoPickFuzzyMatcher ReadFuzzyRules(string jsonFilePath, HashSet<string> finalPickList)
    {
        try
        {
            var json = Global.ReadAllTextIfExist(jsonFilePath);
            if (string.IsNullOrEmpty(json))
            {
                return AutoPickFuzzyMatcher.Empty;
            }

            // 新增的内部配置，按项目约定使用 Newtonsoft.Json
            var ruleMap = JsonConvert.DeserializeObject<Dictionary<string, string?>>(json);
            if (ruleMap is null || ruleMap.Count == 0)
            {
                return AutoPickFuzzyMatcher.Empty;
            }

            var rules = new List<AutoPickFuzzyRule>(ruleMap.Count);
            foreach (var (pattern, text) in ruleMap)
            {
                var error = AutoPickFuzzyMatcher.Validate(pattern, text);
                if (error is not null)
                {
                    _logger.LogWarning("自动拾取模糊匹配规则 {Pattern} 无效：{Reason}", pattern, error);
                    continue;
                }

                if (finalPickList.Contains(text!))
                {
                    rules.Add(new AutoPickFuzzyRule(pattern, text!));
                }
            }

            return rules.Count == 0 ? AutoPickFuzzyMatcher.Empty : new AutoPickFuzzyMatcher(rules);
        }
        catch (Exception e)
        {
            _logger.LogError(e, "读取拾取名单配置失败");
            ShowListReadError();
        }

        return AutoPickFuzzyMatcher.Empty;
    }

    /// <summary>
    /// 名单在截图线程上读取，弹窗投递到 UI 线程，不等待用户确认
    /// </summary>
    private static void ShowListReadError()
    {
        TaskControlPlatform.Current.Logger.LogError("读取拾取名单配置失败，请确认名单内容格式");
    }

    private HashSet<string> ReadJson(string jsonFilePath)
    {
        try
        {
            var json = Global.ReadAllTextIfExist(jsonFilePath);
            if (!string.IsNullOrEmpty(json))
            {
                return JsonSerializer.Deserialize<HashSet<string>>(json) ?? [];
            }
        }
        catch (Exception e)
        {
            _logger.LogError(e, "读取拾取名单配置失败");
        }

        return [];
    }

    private HashSet<string> ReadText(string textFilePath)
    {
        try
        {
            var txt = Global.ReadAllTextIfExist(textFilePath);
            if (!string.IsNullOrEmpty(txt))
            {
                // 明确指定使用 char[] 重载版本
                return new HashSet<string>(txt.Split(new char[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries));
            }
        }
        catch (Exception e)
        {
            _logger.LogError(e, "读取拾取名单配置失败");
        }

        return [];
    }

    private List<string> ReadTextList(string textFilePath)
    {
        try
        {
            var txt = Global.ReadAllTextIfExist(textFilePath);
            if (!string.IsNullOrEmpty(txt))
            {
                // 明确指定使用 char[] 重载版本
                return [..txt.Split(['\r', '\n'], StringSplitOptions.RemoveEmptyEntries)];
            }
        }
        catch (Exception e)
        {
            _logger.LogError(e, "读取拾取名单配置失败");
        }

        return [];
    }


    /// <summary>
    /// 用于日志只输出一次
    /// </summary>
    private string _lastText = string.Empty;

    /// <summary>
    /// 用于日志只输出一次
    /// </summary>
    private int _prevClickFrameIndex = -1;

    private Rect _pendingInteractionRect;
    private int _pendingInteractionFrameCount;

    private const int InteractionPositionTolerance = 12;

    //private int _fastModePickCount = 0;

    public void OnCapture(CaptureContent content)
    {
        _autoPickAssets = AutoPickAssets.Get(content.CaptureRectArea, _configProvider.AutoPickConfig.PickKey);
        _pickRo = _autoPickAssets.PickRo;
        if (StopCount > 0) return;

        var speedTimer = new SpeedTimer();

        using var foundRectArea = content.CaptureRectArea.Find(_pickRo);

        if (foundRectArea.IsEmpty())
        {
            ResetPendingInteraction();

            // 没有识别到F键，先判断是否有滚轮图标信息
            if (HasScrollIcon(content.CaptureRectArea))
            {
                // 滚轮下
                _inputBackend.Scroll(2);
                Thread.Sleep(50);
            }

            return;
        }

        speedTimer.Record($"识别到拾取键");

        if (_externalConfig is { ForceInteraction: true })
        {
            LogPick(content, "直接拾取");
            _inputBackend.KeyPress(_autoPickAssets.PickVk);
            return;
        }

        var scale = _systemInfo.AssetScale;
        var config = _configProvider.AutoPickConfig;
        EnsureLists(config);

        // 存在 L 键位是千星奇遇，无需拾取
        using var lKeyRa = content.CaptureRectArea.Find(RecognitionAssets.Get("AutoPick", "L", content.CaptureRectArea));
        if (lKeyRa.IsExist())
        {
            ResetPendingInteraction();
            return;
        }

        // 识别到拾取键，开始识别物品图标
        var isExcludeIcon = false;
        var iconRoi = new Rect(
            foundRectArea.X + (int)(config.ItemIconLeftOffset * scale), foundRectArea.Y,
            (int)((config.ItemTextLeftOffset - config.ItemIconLeftOffset) * scale), foundRectArea.Height);
        var chatIconRo = RecognitionAssets.Get("AutoSkip", "ChatIcon", content.CaptureRectArea).Clone();
        chatIconRo.RegionOfInterest = iconRoi;
        using var chatIconRa = content.CaptureRectArea.Find(chatIconRo);
        speedTimer.Record("识别聊天图标");
        if (!chatIconRa.IsEmpty())
        {
            // 物品图标是聊天气泡，一般是NPC对话，文字不在白名单不拾取
            isExcludeIcon = true;
        }
        else
        {
            var settingsIconRo = RecognitionAssets.Get("AutoPick", "SettingsIcon", content.CaptureRectArea).Clone();
            settingsIconRo.RegionOfInterest = iconRoi;
            using var settingsIconRa = content.CaptureRectArea.Find(settingsIconRo);
            speedTimer.Record("识别设置图标");
            if (!settingsIconRa.IsEmpty())
            {
                // 物品图标是设置图标，一般是解谜、活动、电梯等
                isExcludeIcon = true;
            }
        }

        if (isExcludeIcon)
        {
            ResetPendingInteraction();
        }

        if (config.Mode == AutoPickMode.Whitelist)
        {
            // 白名单模式下，安全图标排除优先于拾取列表。
            if (isExcludeIcon)
            {
                return;
            }
        }
        else if (!config.BlacklistModePickEnabled && isExcludeIcon)
        {
            // 默认不拾取且没有拾取规则直接放弃OCR
            return;
        }

        if (!isExcludeIcon && !HasStableInteractionPrompt(foundRectArea))
        {
            return;
        }

        //if (config.FastModeEnabled && !isExcludeIcon)
        //{
        //    _fastModePickCount++;
        //    if (_fastModePickCount > 2)
        //    {
        //        _fastModePickCount = 0;
        //        LogPick(content, "急速拾取");
        //        Simulation.SendInput.Keyboard.KeyPress(VirtualKeyCode.VK_F);
        //    }
        //    return;
        //}

        // 这类文字识别比较特殊，都是针对某个场景的文字识别，所以暂时未抽象到识别对象中
        // 计算出文字区域
        var textRect = new Rect(foundRectArea.X + (int)(config.ItemTextLeftOffset * scale), foundRectArea.Y,
            (int)((config.ItemTextRightOffset - config.ItemTextLeftOffset) * scale), foundRectArea.Height);
        if (textRect.X + textRect.Width > content.CaptureRectArea.CacheGreyMat.Width
            || textRect.Y + textRect.Height > content.CaptureRectArea.CacheGreyMat.Height)
        {
            Debug.WriteLine("AutoPickTrigger: 文字区域 out of range");
            return;
        }

        using var gradMat = new Mat(content.CaptureRectArea.CacheGreyMat,
            new Rect(textRect.X, textRect.Y, textRect.Width, Math.Min(textRect.Height, 3)));
        using var sobelMat = gradMat.Sobel(MatType.CV_32F, 1, 0);
        var avgGrad = sobelMat.Mean().Val0;
        if (avgGrad < -3)
        {
            Debug.WriteLine($"AutoPickTrigger: 已在拾取中，跳过本次拾取 {avgGrad}");
            return;
        }

        string text;
        if (config.OcrEngine == nameof(PickOcrEngineEnum.Yap))
        {
            using var textMat = new Mat(content.CaptureRectArea.CacheGreyMat, textRect);
            text = _yapRecognizer.Recognize(textMat);
        }
        else
        {
            using var textMat = new Mat(content.CaptureRectArea.SrcMat, textRect);
            text = _paddleRecognizer.Recognize(textMat);
        }

        speedTimer.Record("文字识别");
        if (!string.IsNullOrEmpty(text))
        {
            // 处理OCR识别结果，清理无效字符并确保引号配对
            text = ProcessOcrText(text);

            if (DoNotPick(text))
            {
                return;
            }

            // 单个字符不拾取，盐、糖除外
            if (text.Length <= 1 && text != "盐" && text != "糖")
            {
                return;
            }

            if (config.Mode == AutoPickMode.Whitelist)
            {
                if (_whitelistModeFinalPickList.Contains(text))
                {
                    LogPick(content, text);
                    _inputBackend.KeyPress(_autoPickAssets.PickVk);
                    ResetPendingInteraction();
                }
                else if (_whitelistFuzzyMatcher.TryMatch(text, out var fuzzyRule)
                         && !_whitelistModeDoNotPickList.Contains(text))
                {
                    // 精确未命中时才尝试模糊匹配；OCR 原文命中不拾取列表时以用户排除为准
                    LogFuzzyPick(content, fuzzyRule, text);
                    _inputBackend.KeyPress(_autoPickAssets.PickVk);
                    ResetPendingInteraction();
                }

                return;
            }

            if (config.BlacklistModePickEnabled && _whiteList.Contains(text))
            {
                LogPick(content, text);
                _inputBackend.KeyPress(_autoPickAssets.PickVk);
                ResetPendingInteraction();
                return;
            }

            speedTimer.Record("白名单判断");

            if (isExcludeIcon)
            {
                //Debug.WriteLine("AutoPickTrigger: 物品图标是聊天气泡，一般是NPC对话，不拾取");
                return;
            }

            if (_blackList.Contains(text))
            {
                return;
            }

            if (_fuzzyBlackList.Count > 0)
            {
                if (_fuzzyBlackList.Any(item => text.Contains(item)))
                {
                    return;
                }
            }

            speedTimer.Record("黑名单判断");

            LogPick(content, text);
            _inputBackend.KeyPress(_autoPickAssets.PickVk);
            ResetPendingInteraction();
        }

        speedTimer.DebugPrint();
    }

    private bool HasStableInteractionPrompt(Region foundRectArea)
    {
        if (_requiredStableInteractionFrames <= 1)
        {
            return true;
        }

        var currentRect = new Rect(
            foundRectArea.X,
            foundRectArea.Y,
            foundRectArea.Width,
            foundRectArea.Height);
        if (_pendingInteractionFrameCount > 0
            && Math.Abs(currentRect.X - _pendingInteractionRect.X) <= InteractionPositionTolerance
            && Math.Abs(currentRect.Y - _pendingInteractionRect.Y) <= InteractionPositionTolerance)
        {
            _pendingInteractionFrameCount++;
        }
        else
        {
            _pendingInteractionFrameCount = 1;
        }

        _pendingInteractionRect = currentRect;
        return _pendingInteractionFrameCount >= _requiredStableInteractionFrames;
    }

    private void ResetPendingInteraction()
    {
        _pendingInteractionRect = default;
        _pendingInteractionFrameCount = 0;
    }

    private bool DoNotPick(string text)
    {
        // 唯一一个动态拾取项，特殊处理，不拾取
        if (text.Contains("长时间"))
        {
            return true;
        }

        // 纳塔部落中文名特殊处理，不拾取
        if (text.Contains("我在") && (text.Contains("声望") || text.Contains("回声") || text.Contains("悬木人") ||
                                    text.Contains("流泉")))
        {
            return true;
        }

        // 挪德卡莱聚所中文名特殊处理，不拾取
        if (text.Contains("聚所"))
        {
            return true;
        }

        if (text.Contains("霜月") && text.Contains("坊"))
        {
            return true;
        }

        if (text.Contains("叮铃") || text.Contains("眶螂") || (text.Contains("蛋卷") && text.Contains("坊")))
        {
            return true;
        }

        if (text.Contains("西风成垒") || text.Contains("望崖营壁") || text.Contains("魔女的花园"))
        {
            return true;
        }
        
        if (text.Contains("月谕圣牌"))
        {
            return true;
        }

        return false;
    }

    public static Rect GetWhiteTextBoundingRect(Mat textMat)
    {
        // 预处理提取纯白色文字
        var processedMat = new Mat();
        // 提取白色文字 (255,255,255)
        Cv2.InRange(textMat, new Scalar(254, 254, 254), new Scalar(255, 255, 255), processedMat);
        // 形态学操作，先腐蚀后膨胀，去除噪点并保持文字完整
        var kernel = Cv2.GetStructuringElement(MorphShapes.Rect, new Size(2, 2));
        Cv2.MorphologyEx(processedMat, processedMat, MorphTypes.Open, kernel, iterations: 1);
        Cv2.Dilate(processedMat, processedMat, kernel, iterations: 1);
        // 寻找非零区域，即文字区域
        Rect boundingRect = Cv2.BoundingRect(processedMat);
        return boundingRect;
    }


    private bool HasScrollIcon(ImageRegion captureRectArea)
    {
        // 固定区域颜色判断
        // (1062,537)  (255,233,44) 黄色
        // (1062,524)  (255,255,255) 白色
        // (1062,583)  (255,255,255) 白色
        var mat = captureRectArea.SrcMat;
        var color1 = mat.At<Vec3b>(537, 1062);
        var color2 = mat.At<Vec3b>(524, 1062);
        var color3 = mat.At<Vec3b>(554, 1062);
        // BGR 的格式
        if (color1.Item2 == 255 && color1.Item1 == 233 && color1.Item0 == 44
            && color2.Item2 == 255 && color2.Item1 == 255 && color2.Item0 == 255
            && color3.Item2 == 255 && color3.Item1 == 255 && color3.Item0 == 255)
        {
            return true;
        }

        return false;
    }


    /// <summary>
    /// 相同文字前后3帧内只输出一次
    /// </summary>
    /// <param name="content"></param>
    /// <param name="text"></param>
    private void LogPick(CaptureContent content, string text)
    {
        if (ShouldLogPick(content, text))
        {
            _logger.LogInformation("交互或拾取：{Text}", text);
        }
    }

    /// <summary>
    /// 模糊匹配拾取的日志，按准确名称去重，去重规则与 <see cref="LogPick"/> 相同。
    /// 准确名称必须是第一个占位符：LogParse 按 交互或拾取："(.+?)" 统计拾取物品。
    /// </summary>
    /// <param name="content">截图内容</param>
    /// <param name="rule">命中的模糊匹配规则</param>
    /// <param name="ocrText">OCR 识别出的文字</param>
    private void LogFuzzyPick(CaptureContent content, AutoPickFuzzyRule rule, string ocrText)
    {
        if (ShouldLogPick(content, rule.Text))
        {
            _logger.LogInformation("交互或拾取：{Text}", rule.Text);
            _logger.LogInformation("模糊匹配成功，OCR 识别为 {OcrText}）",ocrText);
        }
    }

    /// <summary>
    /// 判断本次拾取是否需要输出日志，并记下本次拾取的文字和帧号
    /// </summary>
    /// <param name="content">截图内容</param>
    /// <param name="text">用于去重的文字</param>
    /// <returns>是否需要输出日志</returns>
    private bool ShouldLogPick(CaptureContent content, string text)
    {
        var shouldLog = _lastText != text || (_lastText == text && Math.Abs(content.FrameIndex - _prevClickFrameIndex) >= 5);
        _lastText = text;
        _prevClickFrameIndex = content.FrameIndex;
        return shouldLog;
    }

    /// <summary>
    /// 高性能处理OCR识别的文字结果
    /// 1. 替换【、[ 为「，替换】、] 为」
    /// 2. 清理左边非「字符和中文的字符
    /// 3. 清理右边非」字符和中文的字符  
    /// 4. 确保引号配对：有「必有」，有」必有「
    /// </summary>
    /// <param name="text">OCR识别的原始文字</param>
    /// <returns>处理后的文字</returns>
    private static string ProcessOcrText(string text)
    {
        if (string.IsNullOrEmpty(text))
            return text;

        // 0. 首先替换相似的括号字符并删除换行符、空格，使用Span<char>进行原地替换以获得最佳性能
        Span<char> chars = stackalloc char[text.Length];
        text.AsSpan().CopyTo(chars);

        int writeIndex = 0;
        bool hasChanges = false;

        for (int i = 0; i < chars.Length; i++)
        {
            char c = chars[i];

            // 跳过换行符、回车符、空格、制表符等空白字符
            if (char.IsWhiteSpace(c))
            {
                hasChanges = true;
                continue;
            }

            // 替换括号字符
            if (c == '【' || c == '[')
            {
                chars[writeIndex++] = '「';
                hasChanges = true;
            }
            else if (c == '】' || c == ']')
            {
                chars[writeIndex++] = '」';
                hasChanges = true;
            }
            else
            {
                chars[writeIndex++] = c;
            }
        }

        // 如果有变化，使用处理后的字符；否则使用原字符串的Span
        ReadOnlySpan<char> span = hasChanges ? chars.Slice(0, writeIndex) : text.AsSpan();
        int start = 0;
        int end = span.Length - 1;

        // 1. 从左边开始，删除非「字符和中文的字符
        while (start <= end)
        {
            char c = span[start];
            if (c == '「' || (c >= 0x4E00 && c <= 0x9FFF)) // 「字符或中文字符
                break;
            start++;
        }

        // 2. 从右边开始，删除非」字符和中文的字符
        while (end >= start)
        {
            char c = span[end];
            if (c == '」' || c == '！' || (c >= 0x4E00 && c <= 0x9FFF)) // 」字符或中文字符
                break;
            end--;
        }

        // 如果所有字符都被删除了
        if (start > end)
            return string.Empty;

        // 获取清理后的文字
        var cleanedSpan = span.Slice(start, end - start + 1);

        // 3. 检查并补充引号配对
        bool hasLeftQuote = false;
        bool hasRightQuote = false;

        // 快速扫描是否存在引号
        for (int i = 0; i < cleanedSpan.Length; i++)
        {
            if (cleanedSpan[i] == '「')
                hasLeftQuote = true;
            else if (cleanedSpan[i] == '」')
                hasRightQuote = true;
        }

        // 根据引号配对规则补充
        if (hasLeftQuote && !hasRightQuote)
        {
            // 有「但没有」，在末尾补充」
            Debug.WriteLine("补充缺失的右引号");
            return string.Concat(cleanedSpan, "」");
        }
        else if (hasRightQuote && !hasLeftQuote)
        {
            // 有」但没有「，在开头补充「
            Debug.WriteLine("补充缺失的左引号");
            return string.Concat("「", cleanedSpan);
        }

        return cleanedSpan.ToString();
    }
}
