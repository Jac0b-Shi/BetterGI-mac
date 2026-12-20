using BetterGenshinImpact.Service.Notification.Model;
using System.Collections.Generic;
using System;
using BetterGenshinImpact.Core.Recognition.OCR;
using BetterGenshinImpact.Core.Recognition.ONNX;
using BetterGenshinImpact.GameTask.AutoDomain;
using BetterGenshinImpact.GameTask;
using BetterGenshinImpact.GameTask.Model;
using BetterGenshinImpact.GameTask.Model.Area;
using BetterGenshinImpact.GameTask.Common.Map;
using NotifyService = BetterGenshinImpact.Service.Notification.Notify;
using BetterGenshinImpact.Service.Notification.Model.Enum;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace BetterGenshinImpact.Core.Runtime.Windows;

public sealed class WindowsAutoDomainRuntimePlatform : IAutoDomainRuntimePlatform
{
    public ISystemInfo SystemInfo => TaskContext.Instance().SystemInfo;
    public IOcrService OcrService => OcrFactory.Paddle;
    public ILogger<AutoDomainTask> Logger => App.GetLogger<AutoDomainTask>();

    public BgiYoloPredictor CreateTreePredictor() => App.ServiceProvider
        .GetRequiredService<BgiOnnxFactory>().CreateYoloPredictor(BgiOnnxModel.BgiTree);

    public void DrawCameraDirection(ImageRegion region, double angle) =>
        CameraOrientation.DrawDirection(region, angle);

    public IDisposable AddAutoEatTriggerLease() => TaskTriggerDispatcher.Instance().AddTrigger("AutoEat", null);

    public void AddAutoEatTrigger() => TaskTriggerDispatcher.Instance().AddTrigger("AutoEat", null);

    public void Notify(AutoDomainNotification notification, string message,
        IReadOnlyDictionary<string, int>? rewards = null)
    {
        var eventType = notification switch
        {
            AutoDomainNotification.Start => NotificationEvent.DomainStart,
            AutoDomainNotification.Retry => NotificationEvent.DomainRetry,
            AutoDomainNotification.Reward => NotificationEvent.DomainReward,
            AutoDomainNotification.End => NotificationEvent.DomainEnd,
            _ => throw new ArgumentOutOfRangeException(nameof(notification)),
        };
        if (notification == AutoDomainNotification.Retry)
            NotifyService.Event(eventType).Error(message);
        else if (notification is AutoDomainNotification.End or AutoDomainNotification.Reward)
            DomainNotificationData.CreateSuccess(eventType, message, rewards).Send();
        else
            NotifyService.Event(eventType).Success(message);
    }
}
