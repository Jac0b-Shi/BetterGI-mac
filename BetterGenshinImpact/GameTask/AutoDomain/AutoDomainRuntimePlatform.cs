using System.Collections.Generic;
using BetterGenshinImpact.Core.Recognition.OCR;
using BetterGenshinImpact.Core.Recognition.ONNX;
using BetterGenshinImpact.GameTask.Model;
using BetterGenshinImpact.GameTask.Model.Area;
using Microsoft.Extensions.Logging;

namespace BetterGenshinImpact.GameTask.AutoDomain;

public enum AutoDomainNotification
{
    Start,
    Retry,
    Reward,
    End,
}

public interface IAutoDomainRuntimePlatform
{
    ISystemInfo SystemInfo { get; }
    IOcrService OcrService { get; }
    ILogger<AutoDomainTask> Logger { get; }
    BgiYoloPredictor CreateTreePredictor();
    void DrawCameraDirection(ImageRegion region, double angle);
    void AddAutoEatTrigger();
    System.IDisposable? AddAutoEatTriggerLease() { AddAutoEatTrigger(); return null; }
    void Notify(AutoDomainNotification notification, string message,
        IReadOnlyDictionary<string, int>? rewards = null);
}
