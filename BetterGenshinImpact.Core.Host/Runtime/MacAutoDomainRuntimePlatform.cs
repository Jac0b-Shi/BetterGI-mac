using BetterGenshinImpact.Service.Notification.Model;
using System.Collections.Generic;
using BetterGenshinImpact.Core.Recognition;
using BetterGenshinImpact.Core.Recognition.OCR;
using BetterGenshinImpact.Core.Recognition.ONNX;
using BetterGenshinImpact.GameTask;
using BetterGenshinImpact.GameTask.AutoDomain;
using BetterGenshinImpact.GameTask.Model;
using BetterGenshinImpact.GameTask.Model.Area;
using BetterGenshinImpact.Service.Notification.Model.Enum;
using Microsoft.Extensions.Logging;
using OpenCvSharp;
using NotifyService = BetterGenshinImpact.Service.Notification.Notify;

namespace BetterGenshinImpact.Core.Host.Runtime;

public sealed class MacAutoDomainRuntimePlatform(
    Func<ISystemInfo> systemInfo,
    MacImageRegionOcrService ocrService,
    ILoggerFactory loggerFactory) : IAutoDomainRuntimePlatform
{
    public ISystemInfo SystemInfo => systemInfo();
    public IOcrService OcrService => ocrService;
    public ILogger<AutoDomainTask> Logger { get; } = loggerFactory.CreateLogger<AutoDomainTask>();

    public BgiYoloPredictor CreateTreePredictor() =>
        ocrService.CreateYoloPredictor(BgiOnnxModel.BgiTree);

    public void DrawCameraDirection(ImageRegion region, double angle)
    {
        var rectangle = new Rect(region.Width / 2 - 35, 24, 70, 24);
        OverlayDrawPlatform.Current.SetLabels("AutoDomainCamera", region,
            [new OverlayLabel(rectangle, $"{angle:0} deg", true)]);
    }

    public void AddAutoEatTrigger() => GameTaskManager.RequestTrigger("AutoEat", null);

    public IDisposable AddAutoEatTriggerLease() => GameTaskManager.RequestTriggerLease("AutoEat", null);

    public void Notify(AutoDomainNotification notification, string message,
        IReadOnlyDictionary<string, int>? rewards = null)
    {
        var eventName = notification switch
        {
            AutoDomainNotification.Start => NotificationEvent.DomainStart,
            AutoDomainNotification.Retry => NotificationEvent.DomainRetry,
            AutoDomainNotification.Reward => NotificationEvent.DomainReward,
            AutoDomainNotification.End => NotificationEvent.DomainEnd,
            _ => throw new ArgumentOutOfRangeException(
                nameof(notification), notification, null),
        };
        if (notification == AutoDomainNotification.Retry)
            NotifyService.Event(eventName).Error(message);
        else if (notification is AutoDomainNotification.End or AutoDomainNotification.Reward)
            DomainNotificationData.CreateSuccess(eventName, message, rewards).Send();
        else
            NotifyService.Event(eventName).Success(message);
    }
}
