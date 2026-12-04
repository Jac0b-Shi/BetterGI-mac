using BetterGenshinImpact.GameTask;
using BetterGenshinImpact.GameTask.Model;
using System;

namespace BetterGenshinImpact.Core.Runtime.Windows;

public sealed class WindowsTaskParameterPlatform : ITaskParameterPlatform
{
    public string GameCultureInfoName => TaskContext.Instance().Config.OtherConfig.GameCultureInfoName;
}
