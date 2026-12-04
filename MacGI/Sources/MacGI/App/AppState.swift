import AppKit
import Darwin
import Foundation
import SwiftUI
import UniformTypeIdentifiers
import UserNotifications

struct CoreCatalogIssue: Equatable, Sendable {
    let path: String
    let message: String
}

struct RedeemCodeClipboardPrompt: Identifiable, Equatable {
    let id = UUID()
    let sourceText: String
}

struct ScriptSubscriptionClipboardPrompt: Identifiable, Equatable {
    let id = UUID()
    let sourceText: String
    let paths: [String]
}

enum AppStatus: String, CaseIterable, Identifiable {
    case idle
    case running
    case paused
    case error

    var id: String { rawValue }

    var label: String {
        switch self {
        case .idle: "Idle"
        case .running: "Running"
        case .paused: "Paused"
        case .error: "Error"
        }
    }

    var tint: Color {
        switch self {
        case .idle: BGIColors.muted
        case .running: BGIColors.success
        case .paused: BGIColors.warning
        case .error: BGIColors.danger
        }
    }
}

enum RuntimeStatus: String, CaseIterable, Identifiable {
    case starting
    case provisioning
    case lost
    case detected
    case ready
    case missing
    case ok
    case error

    var id: String { rawValue }

    var label: String {
        switch self {
        case .starting: "Starting"
        case .provisioning: "Provisioning"
        case .lost: "Lost"
        case .detected: "Detected"
        case .ready: "Ready"
        case .missing: "Missing"
        case .ok: "OK"
        case .error: "Error"
        }
    }

    var tint: Color {
        switch self {
        case .lost, .missing, .error: BGIColors.danger
        case .starting, .provisioning: BGIColors.warning
        case .detected, .ready, .ok: BGIColors.success
        }
    }
}

enum RuntimeLifecycle: String, CaseIterable, Identifiable {
    case stopped
    case starting
    case running
    case stopping
    case failed

    var id: String { rawValue }

    var isTransitioning: Bool { self == .starting || self == .stopping }
}

enum LogLevel: String, CaseIterable, Identifiable, Sendable, Comparable {
    case trace
    case debug
    case info
    case warn
    case error

    var id: String { rawValue }

    var label: String {
        switch self {
        case .trace: "TRC"
        case .debug: "DBG"
        case .info: "INF"
        case .warn: "WRN"
        case .error: "ERR"
        }
    }

    var settingsTitle: String {
        switch self {
        case .trace: "Trace"
        case .debug: "Debug"
        case .info: "Info"
        case .warn: "Warning"
        case .error: "Error"
        }
    }

    private var severity: Int {
        switch self {
        case .trace: 0
        case .debug: 1
        case .info: 2
        case .warn: 3
        case .error: 4
        }
    }

    static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
        lhs.severity < rhs.severity
    }

    var tint: Color {
        switch self {
        case .trace: BGIColors.muted
        case .debug: BGIColors.accent
        case .info: BGIColors.success
        case .warn: BGIColors.warning
        case .error: BGIColors.danger
        }
    }
}

enum NavigationPage: String, CaseIterable, Identifiable {
    case launch
    case realtime
    case soloTask
    case oneDragon
    case music
    case scheduler
    case jsScript
    case mapTracking
    case recordReplay
    case macro
    case hotkey
    case keyBinding
    case notification
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .launch: "启动"
        case .realtime: "实时触发"
        case .soloTask: "独立任务"
        case .oneDragon: "一条龙"
        case .music: "自动演奏"
        case .scheduler: "调度器"
        case .jsScript: "JS 脚本"
        case .mapTracking: "地图追踪"
        case .recordReplay: "录制回放"
        case .macro: "辅助操控"
        case .hotkey: "快捷键"
        case .keyBinding: "按键绑定"
        case .notification: "通知"
        case .settings: "Settings"
        }
    }

    var subtitle: String {
        switch self {
        case .launch: "截图器与启动"
        case .realtime: "自动化任务"
        case .soloTask: "独立运行"
        case .oneDragon: "无人值守"
        case .music: "曲谱播放"
        case .scheduler: "全自动"
        case .jsScript: "脚本仓库"
        case .mapTracking: "路径追踪"
        case .recordReplay: "键鼠脚本"
        case .macro: "宏与操控"
        case .hotkey: "全局热键"
        case .keyBinding: "游戏键位"
        case .notification: "推送设置"
        case .settings: "软件设置"
        }
    }

    var symbolName: String {
        switch self {
        case .launch: "play"
        case .realtime: "timer"
        case .soloTask: "checklist"
        case .oneDragon: "tray.full"
        case .music: "music.note.list"
        case .scheduler: "cpu"
        case .jsScript: "doc.text"
        case .mapTracking: "map"
        case .recordReplay: "record.circle"
        case .macro: "gamecontroller"
        case .hotkey: "bolt"
        case .keyBinding: "keyboard"
        case .notification: "bell"
        case .settings: "gearshape"
        }
    }

    var isAutomationChild: Bool {
        switch self {
        case .scheduler, .jsScript, .mapTracking, .recordReplay:
            true
        default:
            false
        }
    }
}

struct MacGIFeature: Identifiable, Equatable {
    let id: String
    var name: String
    var detail: String
    var statusText: String
    var icon: BGIIcon
    var isEnabled: Bool
    var canSetEnabled: Bool
    var settingsAvailable: Bool
    var autoHangoutEventEnabled: Bool?
}

struct LogEntry: Identifiable, Equatable, Sendable {
    let id = UUID()
    let timestamp: Date
    let level: LogLevel
    let message: String

    var timeText: String {
        LogEntry.formatter.string(from: timestamp)
    }

    static let formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }()
}

struct RuntimeMetric: Identifiable {
    let id = UUID()
    var title: String
    var value: String
    var status: RuntimeStatus
}

struct OverlayStatusItem: Identifiable {
    let id: String
    var glyph: String
    var name: String
    var isEnabled: Bool
}

struct OverlayDisplayMetric: Identifiable {
    let id: String
    var name: String
    var value: String
}

struct PreparedCoreInputDispatch {
    let action: InputAction
    let targetWindow: WindowInfo
    let dispatcher: any InputDispatching
    let deliveryMode: InputDeliveryMode

    func perform() throws -> CGEventDispatchReport {
        try dispatcher.perform(action, targetWindow: targetWindow)
    }
}

enum CoreInputDispatchPreparation {
    case immediate(InputSafetyGate.GateResult)
    case dispatch(PreparedCoreInputDispatch)
}

struct PreparedCoreInputQuery {
    let query: InputQuery
    let targetWindow: WindowInfo
    let dispatcher: any InputDispatching
    let deliveryMode: InputDeliveryMode

    func perform() throws -> Bool {
        try dispatcher.query(query, targetWindow: targetWindow)
    }
}

@MainActor
final class AppState: ObservableObject {
    @Published var selectedPage: NavigationPage = .launch
    @Published var appStatus: AppStatus = .idle
    @Published var gameWindowStatus: RuntimeStatus = .missing
    @Published var captureStatus: RuntimeStatus = .missing
    @Published var inputStatus: RuntimeStatus = .missing
    @Published var coreStatus: RuntimeStatus = .starting
    @Published private(set) var coreArtifactProgress: BetterGICoreArtifactProgress?
    @Published private(set) var screenCapturePermissionGranted = false
    @Published private(set) var screenCaptureAuthorizationState: ScreenCaptureAuthorizationState = .checking
    @Published private(set) var accessibilityPermissionGranted = false
    @Published private(set) var screenCapturePermissionRequestMessage: String?
    @Published private(set) var runtimeLifecycleMessage = "运行时尚未启动。"
    @Published var runtimeLifecycle: RuntimeLifecycle = .stopped {
        didSet {
            recomputeHUDPresentation()
            refreshHotKeyMonitor()
        }
    }
    @Published var isHUDVisible = false {
        didSet { recomputeHUDPresentation() }
    }
    @Published private(set) var isGameWindowFrontmost = false
    @Published private(set) var isHUDPresented = false
    @Published var hideHUDWhenGameUnfocused = true {
        didSet {
            userDefaults.set(hideHUDWhenGameUnfocused, forKey: Self.hideHUDWhenGameUnfocusedKey)
            recomputeHUDPresentation()
        }
    }
    @Published var backgroundTextInputPolicy = BackgroundTextInputPolicy.waitForForeground {
        didSet {
            userDefaults.set(
                backgroundTextInputPolicy.rawValue,
                forKey: Self.backgroundTextInputPolicyKey)
        }
    }
    @Published var hudOpacity = 0.82
    @Published var hudMaxLogLines = 5
    @Published var hudMinimumLogLevel = LogLevel.info {
        didSet {
            userDefaults.set(
                hudMinimumLogLevel.rawValue,
                forKey: Self.hudMinimumLogLevelKey)
        }
    }
    @Published var fileMinimumLogLevel = LogLevel.debug {
        didSet {
            userDefaults.set(
                fileMinimumLogLevel.rawValue,
                forKey: Self.fileMinimumLogLevelKey)
        }
    }
    @Published var showOverlayLogBox = true
    @Published var showOverlayStatus = true
    @Published var showOverlayMetrics = true
    @Published private(set) var systemMetrics = MacSystemMetricsSnapshot.empty
    @Published var showOverlayBorder = true
    @Published var showOverlayRecognition = true
    @Published var showOverlayDirections = true
    @Published var showOverlayMapPoints = true
    @Published var overlayUidCoverEnabled = true
    @Published var overlayLayoutEditEnabled = false {
        didSet { recomputeHUDPresentation() }
    }
    let coreOverlayStore = CoreOverlayStore()
    @Published var showHUDOnStart = true
    @Published var debugPageEnabled = true
    @Published var debugConfidence = 0.86
    @Published var dispatcherIntervalMs = 50
    @Published private(set) var allowRuntimeRealInput: Bool
    let dryRunLaunchEnabled: Bool
    @Published var schedulerGroups: [BetterGIScriptGroupSummary] = []
    @Published var scriptProjects: [BetterGIScriptProjectSummary] = []
    @Published var schedulerCatalogIssues: [CoreCatalogIssue] = []
    @Published var schedulerCatalogStatus = "Core unavailable"
    @Published var selectedSchedulerGroupName = ""
    @Published var schedulerExecutionStatus = "Idle"
    @Published var schedulerExecutionError: String?
    @Published var currentSchedulerProjectID: String?
    @Published var oneDragonConfigs: [BetterGIOneDragonConfigSummary] = []
    @Published var selectedOneDragonConfigName = ""
    @Published var oneDragonDocument: BetterGIOneDragonConfigDocument?
    @Published var oneDragonStatus = BetterGIOneDragonStatus(
        taskID: nil,
        configName: nil,
        state: "idle",
        error: nil)
    @Published var oneDragonCatalogStatus = "Core unavailable"
    @Published private(set) var pathingEntries: [BetterGIPathingEntry] = []
    @Published private(set) var pathingCatalogStatus = "Core unavailable"
    @Published var musicState = BetterGIMusicState.empty
    @Published var musicStatus = "Core unavailable"
    @Published var musicLoading = false
    @Published var selectedMusicTrackIndex: Int?
    @Published var musicSpeed = 1.0
    @Published var musicPlaybackMode = BetterGIMusicPlaybackMode.sequential
    @Published var musicUseCustomBpm = false
    @Published var musicCustomBpm = 120.0
    @Published var musicAutoSwitchInstrument = false
    @Published var musicGuidedMode = false
    @Published var musicGuidedSegmentSize = 5
    @Published var musicGuidedStrictOrder = true
    @Published var musicGuidedAutoDetect = true
    @Published var musicGuidedOverlayEnabled = true
    let musicGuidedKeyMonitor = MusicGuidedKeyMonitor()
    var musicGuidedKeyTask: Task<Void, Never>?
    var musicGuidedEditRevision: UInt64 = 0

    // MARK: Window & capture (typed — not strings)

    /// Currently selected game window.
    @Published var selectedWindow: WindowInfo = .unavailable() {
        didSet {
            updateGameWindowFocus(frontmostPID: frontmostApplicationPID)
            refreshAuxiliaryControlMonitor()
            refreshHotKeyMonitor()
        }
    }

    /// Available game windows from the tracker.
    @Published var availableWindows: [WindowInfo] = []
    var windowPickerOptions: [WindowInfo] {
        availableWindows.filter {
            !$0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    /// Most recently captured frame (nil if no capture session).
    @Published var lastCapturedFrame: CapturedFrame?

    /// Most recent captured image frame for OCR/template matching.
    @Published var lastCaptureImageFrame: CaptureImageFrame?

    /// Key bindings mirrored from BetterGI `KeyBindingsConfig`.
    @Published var keyBindings: KeyBindingsConfig = .bgiDefault


    /// Input safety gate (dry-run, emergency stop, rate limiting).
    let safetyGate: InputSafetyGate

    private let frameProvider = ScreenCaptureKitFrameProvider()
    private var inputDispatcher: any InputDispatching
    private let inputDispatcherWasInjected: Bool
    private let isTargetWindowFrontmost: (WindowInfo) -> Bool
    private let runtimeResourceStore: BGIRuntimeResourceStore
    private let runtimeLogWriter: RuntimeLogFileWriter
    private let userDefaults: UserDefaults
    private let launchArguments: [String]
    @Published private(set) var cloudGameStatus = "使用内置游戏窗口登录国服云原神，可拖动标题栏移动。"
    @Published private(set) var cloudGameReady = false
    @Published private(set) var cloudGameIsOpen = false
    private var cloudWebHost: MacCloudWebViewHost?
    private var pendingCloudClose = false
    private var closingCloudGame = false
    private var changingCloudTarget = false
    private var startAfterCloudSwitch = false

    func openCloudGame() {
        guard !closingCloudGame else { return }
        do {
            if cloudWebHost == nil {
                let host = try MacCloudWebViewHost(defaults: userDefaults)
                host.onStatus = { [weak self, weak host] message, ready in
                    guard let self else { return }
                    self.cloudGameStatus = message; self.cloudGameReady = ready
                    if self.selectedWindow.isHostedCloud, let info = host?.windowInfo() {
                        self.selectedWindow = info
                    }
                }
                host.onUnavailable = { [weak self] in
                    guard let self, self.selectedWindow.isHostedCloud else { return }
                    self.stopRuntime()
                }
                host.onCloseRequested = { [weak self] in self?.closeCloudGame() }
                cloudWebHost = host
            }
            cloudGameIsOpen = true
            cloudWebHost?.open()
            refreshWindows()
        } catch { cloudGameStatus = error.localizedDescription; addLog(.error, cloudGameStatus) }
    }

    func focusCloudGame() { cloudWebHost?.focus() }
    func resizeCloudGame(width: CGFloat) { cloudWebHost?.resize(width: width) }
    func selectCloudGame() {
        guard cloudGameReady, let info = cloudWebHost?.windowInfo() else { return }
        setSelectedWindow(info)
    }

    func closeCloudGame() {
        guard cloudWebHost != nil, !closingCloudGame else { return }
        pendingCloudClose = true
        cloudWebHost?.bridge.suspend()
        if runtimeLifecycle == .running, selectedWindow.isHostedCloud { stopRuntime(); return }
        guard !runtimeLifecycle.isTransitioning, !changingCloudTarget else { return }
        finishCloudClose()
    }

    private func finishCloudClose() {
        guard pendingCloudClose, !closingCloudGame, let host = cloudWebHost else { return }
        closingCloudGame = true
        Task { [weak self] in
            guard let self else { return }
            if self.selectedWindow.isHostedCloud {
                if self.coreStartupInFlight { await self.coreStartupTask?.value }
                self.corePlatformGeneration &+= 1
                await self.betterGICoreSupervisor?.stop()
                self.betterGICoreSupervisor = nil; self.coreStatus = .missing
            }
            await host.close()
            self.pendingCloudClose = false; self.closingCloudGame = false
            self.cloudWebHost = nil; self.cloudGameIsOpen = false; self.cloudGameReady = false
            self.cloudGameStatus = "云原神窗口已关闭。"
            if self.selectedWindow.isHostedCloud {
                self.applySelectedWindow(.unavailable())
            }
            self.refreshWindows()
        }
    }

    private func selectableWindows() -> [WindowInfo] {
        var windows = QuartzWindowEnumerator.enumerateApplicationWindows()
        if let cloud = cloudWebHost?.windowInfo() { windows.append(cloud) }
        return windows
    }

    var inputDeliveryMode: InputDeliveryMode { inputDispatcher.deliveryMode }
    var inputDeliveryCapabilities: InputDeliveryCapabilities {
        inputDispatcher.capabilities
    }
    let latestFrameStore = LatestFrameStore()
    private var runtimeFrameIndex: UInt64 = 0
    private var schedulerExecutionTask: Task<Void, Never>?
    private var oneDragonExecutionTask: Task<Void, Never>?
    var corePlatformGeneration: UInt64 = 0
    var betterGICoreSupervisor: BetterGICoreProcessSupervisor?
    private var coreStartupTask: Task<Void, Never>?
    private let systemMetricsSampler = MacSystemMetricsSampler()
    private var systemMetricsSamplingTask: Task<Void, Never>?
    private var coreStartupInFlight = false
    private var autoStartRuntimePending: Bool
    private var autoStartSchedulerGroupNames: [String]
    private var autoContinueSchedulerProgressName: String?
    private var relativeMouseDiagnosticPending: Bool
    private var scriptRepositoryAutoUpdateTask: Task<Void, Never>?
    private var waitForScriptRepositoryAutoUpdate = false
    private var runtimeLaunchReady = false
    private var runtimeGeometryPixelSize: CGSize?
    private var pendingRuntimeGeometryPixelSize: CGSize?
    private var runtimeGeometryRefreshTask: Task<Void, Never>?
    private var runtimeTargetProcessID: pid_t?
    private var pendingRuntimeWindowSelection: WindowInfo?
    private var manuallySelectedWindowID: CGWindowID?
    private var mapMaskSelectionSaveTask: Task<Void, Never>?
    private var mapMaskPointDetailRequestRevision = 0
    private let keyMouseEventRecorder = MacKeyMouseEventRecorder()
    private var keyMouseRecordingStartTask: Task<Void, Never>?
    private var keyMousePlaybackPollTask: Task<Void, Never>?
    var musicPlaybackPollTask: Task<Void, Never>?
    private var notificationSettingsSaveRevision = 0
    private var notificationSettingsSaveTask: Task<Void, Never>?
    private var commonSettingsSaveRevision = 0
    private var commonSettingsSaveTask: Task<Void, Never>?
    private var notificationChannelSaveRevisions: [String: Int] = [:]
    private var notificationChannelSaveTasks: [String: Task<Void, Never>] = [:]
    private var macroSettingsSaveRevision = 0
    private var hotKeySettingsSaveRevision = 0
    private var keyBindingSettingsSaveRevision = 0
    private var hotKeyMonitorErrorLogged = false
    private lazy var auxiliaryControlMonitor = MacAuxiliaryControlMonitor {
        [weak self] key, isDown in
        self?.handleAuxiliaryControlKey(key, isDown: isDown)
    }
    private lazy var hotKeyMonitor = MacHotKeyMonitor(
        handler: { [weak self] binding, isDown in
            self?.handleHotKey(binding, isDown: isDown)
        },
        captureHandler: { [weak self] id, value, error in
            self?.completeHotKeyCapture(
                id: id, value: value, error: error)
        })
    private var confirmedMapMaskSelectedLabelIDs: Set<String> = []
    private var captureTimestamps: [Date] = []
    @Published private(set) var measuredCaptureFPS = 0
    @Published private(set) var inputBackendSelection: InputBackendSelection

    // MARK: Derived capture metrics (from lastCapturedFrame)

    var captureFPS: Int {
        measuredCaptureFPS
    }

    var frameSize: String {
        lastCapturedFrame?.sizeDescription ?? "Unavailable"
    }

    var pixelFormat: String {
        lastCapturedFrame?.pixelFormatName ?? "Unavailable"
    }

    @Published var logLevelFilter: LogLevel = .trace
    @Published var logSearchText = ""
    @Published var inputActionLog: [String] = []
    @Published var features: [MacGIFeature] = []
    @Published var soloTasks: [BetterGICoreSoloTask] = []
    @Published var soloTaskInputDrafts: [String: String] = [:]
    @Published private(set) var scriptSubscriptionClipboardPrompt:
        ScriptSubscriptionClipboardPrompt?
    @Published var redeemCodeClipboardDraft = ""
    @Published private(set) var redeemCodeClipboardPrompt: RedeemCodeClipboardPrompt?
    @Published private(set) var soloTaskStatus = BetterGICoreSoloTaskStatus(
        taskID: nil, name: nil, state: "idle", error: nil)
    private var didHandleInitialApplicationActivation = false
    private var dismissedRedeemCodeClipboardTexts: Set<String> = []
    @Published private(set) var keyMouseScripts: [BetterGIKeyMouseScript] = []
    @Published private(set) var keyMouseRecordingState = "idle"
    @Published private(set) var keyMousePlaybackStatus = BetterGIKeyMousePlaybackStatus(
        taskID: nil, scriptID: nil, state: "idle", error: nil)
    @Published private(set) var notificationSettings: BetterGINotificationSettings?
    @Published private(set) var commonSettings: BetterGICoreCommonSettings?
    @Published private(set) var notificationTestStatus = ""
    @Published private(set) var notificationBindingStatus: BetterGINotificationBindingStatus?
    private var notificationBindingTask: Task<Void, Never>?
    @Published private(set) var macroSettings: BetterGIMacroSettings?
    @Published private(set) var hotKeyBindings: [BetterGIHotKeyBinding] = []
    @Published private(set) var keyBindingSettings:
        BetterGIKeyBindingSettings?
    @Published private(set) var hotKeyCaptureID: String?
    @Published private(set) var hotKeyStatusMessage = ""
    @Published private(set) var autoGeniusInvokationSettings:
        BetterGICoreAutoGeniusInvokationSettings?
    @Published private(set) var autoCookSettings: BetterGICoreAutoCookSettings?
    @Published private(set) var autoRedeemCodeSettings: BetterGICoreAutoRedeemCodeSettings?
    @Published private(set) var getGridIconsSettings: BetterGICoreGetGridIconsSettings?
    @Published private(set) var autoFishingSettings: BetterGICoreAutoFishingSettings?
    @Published private(set) var autoComboPresentation: BetterGICoreAutoComboPresentation?
    @Published private(set) var autoComboSettings: BetterGICoreAutoComboSettings?
    @Published private(set) var autoComboSettingsSaving = false
    @Published var autoComboProviderDraft = "openai"
    @Published private(set) var autoComboModels: [String] = []
    @Published private(set) var autoComboModelsLoading = false
    @Published var autoComboEndpointDraft = ""
    @Published var autoComboModelDraft = ""
    @Published var autoComboAPIKeyDraft = ""
    @Published var autoComboExtraPromptDraft = ""
    @Published private(set) var autoWoodSettings: BetterGICoreAutoWoodSettings?
    @Published private(set) var autoMusicGameSettings: BetterGICoreAutoMusicGameSettings?
    @Published private(set) var autoBossSettings: BetterGICoreAutoBossSettings?
    @Published private(set) var autoLeyLineOutcropSettings: BetterGICoreAutoLeyLineOutcropSettings?
    @Published private(set) var autoStygianOnslaughtSettings: BetterGICoreAutoStygianOnslaughtSettings?
    @Published private(set) var autoDomainSettings: BetterGICoreAutoDomainSettings?
    @Published private(set) var autoArtifactSalvageSettings: BetterGICoreAutoArtifactSalvageSettings?
    @Published private(set) var autoFightSettings: BetterGICoreAutoFightSettings?
    @Published private(set) var autoEatTriggerSettings: BetterGICoreAutoEatTriggerSettings?
    @Published private(set) var autoPickTriggerSettings: BetterGICoreAutoPickTriggerSettings?
    @Published private(set) var autoSkipTriggerSettings: BetterGICoreAutoSkipTriggerSettings?
    @Published var autoPickExactBlackListDraft = ""
    @Published var autoPickFuzzyBlackListDraft = ""
    @Published var autoPickWhiteListDraft = ""
    @Published var autoPickWhitelistModePickListDraft = ""
    @Published var autoPickWhitelistModeDoNotPickListDraft = ""
    @Published var autoSkipCustomPriorityOptionsDraft = ""
    @Published private(set) var quickTeleportTriggerSettings: BetterGICoreQuickTeleportTriggerSettings?
    @Published private(set) var mapMaskTriggerSettings: BetterGICoreMapMaskTriggerSettings?
    @Published private(set) var skillCdTriggerSettings: BetterGICoreSkillCdTriggerSettings?
    @Published var skillCdRulesDraft: [BetterGICoreSkillCdRule] = []
    @Published var skillCdTextNormalColorDraft = ""
    @Published var skillCdBackgroundNormalColorDraft = ""
    @Published var skillCdTextReadyColorDraft = ""
    @Published var skillCdBackgroundReadyColorDraft = ""
    @Published private(set) var mapMaskPickerSettings: BetterGICoreMapMaskPickerSettings?
    @Published private(set) var mapMaskLabelCategories: [BetterGICoreMapMaskLabel] = []
    @Published private(set) var mapMaskSelectedLabelIDs: Set<String> = []
    @Published private(set) var mapMaskCatalogLoading = false
    @Published private(set) var mapMaskCatalogLoaded = false
    @Published private(set) var isMapMaskPickerOpen = false
    @Published private(set) var selectedMapMaskPointID: String?
    @Published private(set) var mapMaskPointDetail: BetterGICoreMapMaskPointDetail?
    @Published private(set) var mapMaskPointDetailLoading = false
    @Published private(set) var mapMaskPointDetailError: String?
    @Published var recentLogs: [LogEntry] = []

    var onHUDPresentationChanged: ((Bool) -> Void)?
    private var frontmostApplicationPID: pid_t?
    private let screenCapturePermissionCoordinator: ScreenCapturePermissionCoordinator

    init(
        resourceStore: BGIRuntimeResourceStore = .defaultStore(),
        inputDispatcher: (any InputDispatching)? = nil,
        isTargetWindowFrontmost: @escaping (WindowInfo) -> Bool = ForegroundWindowGuard.isTargetFrontmost,
        launchArguments: [String] = ProcessInfo.processInfo.arguments,
        userDefaults: UserDefaults = .standard,
        screenCapturePermissionCoordinator: ScreenCapturePermissionCoordinator? = nil
    ) {
        self.screenCapturePermissionCoordinator =
            screenCapturePermissionCoordinator ?? ScreenCapturePermissionCoordinator()
        self.userDefaults = userDefaults
        self.launchArguments = launchArguments
        dryRunLaunchEnabled = launchArguments.contains("--dry-run")
        safetyGate = InputSafetyGate(
            dryRun: dryRunLaunchEnabled,
            realInputEnabled: !dryRunLaunchEnabled)
        allowRuntimeRealInput = !dryRunLaunchEnabled
        runtimeResourceStore = resourceStore
        runtimeLogWriter = RuntimeLogFileWriter(directory: resourceStore.logURL)
        inputDispatcherWasInjected = inputDispatcher != nil
        let storedInputBackend = userDefaults.string(forKey: Self.inputBackendSelectionKey)
        let selectedInputBackend = InputDispatcherFactory.selection(
            launchArguments: launchArguments,
            storedValue: storedInputBackend)
        inputBackendSelection = inputDispatcher.map {
            $0.deliveryMode == .wineBridge ? .wineBridge : .foregroundCGEvent
        } ?? selectedInputBackend
        self.inputDispatcher = inputDispatcher ?? InputDispatcherFactory.make(
            launchArguments: launchArguments,
            fallbackSelection: selectedInputBackend)
        self.isTargetWindowFrontmost = isTargetWindowFrontmost
        let storedFocusHiding = userDefaults.object(forKey: Self.hideHUDWhenGameUnfocusedKey)
            as? Bool ?? true
        hideHUDWhenGameUnfocused = launchArguments.contains("--disable-hud-focus-hiding")
            ? false
            : storedFocusHiding
        backgroundTextInputPolicy = userDefaults.string(
            forKey: Self.backgroundTextInputPolicyKey)
            .flatMap(BackgroundTextInputPolicy.init(rawValue:))
            ?? .waitForForeground
        hudMinimumLogLevel = userDefaults.string(
            forKey: Self.hudMinimumLogLevelKey)
            .flatMap(LogLevel.init(rawValue:))
            ?? .info
        fileMinimumLogLevel = userDefaults.string(
            forKey: Self.fileMinimumLogLevelKey)
            .flatMap(LogLevel.init(rawValue:))
            ?? .debug
        autoStartSchedulerGroupNames = Self.startGroupNames(from: launchArguments)
        autoContinueSchedulerProgressName =
            Self.taskProgressName(from: launchArguments)
        relativeMouseDiagnosticPending =
            launchArguments.contains("--diagnose-relative-mouse")
        autoStartRuntimePending = launchArguments.contains("--start-runtime")
            || !autoStartSchedulerGroupNames.isEmpty
            || autoContinueSchedulerProgressName != nil
            || relativeMouseDiagnosticPending
        addLog(.info, "betterGI-mac Swift UI initialized")
        addLog(.info, "Input backend: \(self.inputDispatcher.deliveryMode.rawValue)")
        if self.inputDispatcher.capabilities.supportsBackgroundDelivery {
            let wakeButton = CommandLineOptions(launchArguments)
                .value(after: "--wine-foreground-experiment")
                == WineForegroundExperiment.inputContextWakeLeft.rawValue ? "左键" : "中键"
            addLog(
                .warn,
                "Wine Bridge 后台操控已启用：原神窗口失焦后需要发送一次\(wakeButton)点击"
                    + "以恢复输入；点击前会将 Wine 光标定位并确认在游戏客户区中心，"
                    + "无法安全定位时会拒绝本次后台输入。")
        } else if launchArguments.contains("--wine-background-diagnostic") {
            addLog(
                .error,
                "--wine-background-diagnostic does not enable background delivery "
                    + "without Wine Bridge mouse-prime.")
        }
        if dryRunLaunchEnabled {
            addLog(.info, "Dry-Run enabled by --dry-run; real input is disabled")
        }
        if !hideHUDWhenGameUnfocused {
            addLog(.info, "HUD focus hiding is disabled for this launch")
        }
        if relativeMouseDiagnosticPending {
            addLog(
                .info,
                "Relative mouse diagnostic requested; runtime will start automatically.")
        }
        addLog(.info, "Waiting for BetterGI C# Core Host")
        refreshPermissionStatus()
        refreshWindows()
    }

    func beginCoreStartup() {
        startSystemMetricsSampling()
        guard coreStartupTask == nil, !coreStartupInFlight, betterGICoreSupervisor == nil else { return }
        runtimeLaunchReady = true
        NSLog("BetterGI Core startup scheduled")
        coreStartupTask = Task {
            await startBetterGICore()
        }
        attemptAutoStartRuntime()
    }

    func reloadSchedulerGroupsFromCore() {
        Task { [weak self] in
            await self?.loadSchedulerGroupsFromCore()
        }
    }

    func createSchedulerGroup(name: String) async throws {
        let name = try validatedSchedulerGroupName(name)
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        guard currentSchedulerProjectID == nil else {
            throw BetterGICoreRPCError.protocolViolation("调度器运行期间不能修改配置组。")
        }
        try await supervisor.createScriptGroup(name: name)
        selectedSchedulerGroupName = name
        await loadSchedulerGroupsFromCore()
    }

    func copySchedulerGroup(sourceName: String, targetName: String) async throws {
        let targetName = try validatedSchedulerGroupName(targetName)
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        guard currentSchedulerProjectID == nil else {
            throw BetterGICoreRPCError.protocolViolation("调度器运行期间不能修改配置组。")
        }
        try await supervisor.copyScriptGroup(sourceName: sourceName, targetName: targetName)
        selectedSchedulerGroupName = targetName
        await loadSchedulerGroupsFromCore()
    }

    func renameSchedulerGroup(sourceName: String, targetName: String) async throws {
        let targetName = try validatedSchedulerGroupName(targetName)
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        guard currentSchedulerProjectID == nil else {
            throw BetterGICoreRPCError.protocolViolation("调度器运行期间不能修改配置组。")
        }
        try await supervisor.renameScriptGroup(sourceName: sourceName, targetName: targetName)
        selectedSchedulerGroupName = targetName
        await loadSchedulerGroupsFromCore()
    }

    func deleteSchedulerGroup(name: String) async throws {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        guard currentSchedulerProjectID == nil else {
            throw BetterGICoreRPCError.protocolViolation("调度器运行期间不能修改配置组。")
        }
        try await supervisor.deleteScriptGroup(name: name)
        if selectedSchedulerGroupName == name {
            selectedSchedulerGroupName = ""
        }
        await loadSchedulerGroupsFromCore()
    }

    private func validatedSchedulerGroupName(_ name: String) throws -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw BetterGICoreRPCError.protocolViolation("配置组名称不能为空。")
        }
        return trimmed
    }

    func setSchedulerProjectEnabled(projectIndex: Int, enabled: Bool) {
        guard currentSchedulerProjectID == nil else {
            addLog(.error, "Cannot edit scheduler group while it is running.")
            return
        }
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else {
            addLog(.error, "Cannot edit scheduler group: Core or selected group is unavailable.")
            return
        }
        Task { [weak self] in
            do {
                try await supervisor.setScriptGroupProjectEnabled(
                    groupName: group.name, projectIndex: projectIndex, enabled: enabled
                )
                await self?.loadSchedulerGroupsFromCore()
                self?.addLog(.info, "Core updated project \(projectIndex) to \(enabled ? "Enabled" : "Disabled").")
            } catch {
                self?.addLog(.error, "Core project update failed: \(error.localizedDescription)")
            }
        }
    }

    func loadProjectCommonSettings(_ projectIndex: Int) async throws -> BetterGIProjectCommonSettings {
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else {
            throw BetterGICoreRPCError.socket("Core or selected script group is unavailable.")
        }
        return try await supervisor.projectCommonSettings(groupName: group.name, projectIndex: projectIndex)
    }

    func loadLogParseSettings() async throws -> BetterGILogParseSettings {
        guard let supervisor = betterGICoreSupervisor,
              let group = selectedSchedulerGroup
        else {
            throw BetterGICoreRPCError.socket(
                "Core or selected script group is unavailable.")
        }
        return try await supervisor.logParseSettings(groupName: group.name)
    }

    func generateLogParse(
        _ settings: BetterGILogParseSettings
    ) async throws -> BetterGILogParseGenerationResult {
        guard let supervisor = betterGICoreSupervisor,
              let group = selectedSchedulerGroup,
              group.name == settings.groupName
        else {
            throw BetterGICoreRPCError.socket(
                "Core or selected script group changed while generating log analysis.")
        }
        let result = try await supervisor.generateLogParse(
            groupName: group.name,
            settings: settings)
        for message in result.statusMessages {
            addLog(.info, "日志分析：\(message)")
        }
        guard NSWorkspace.shared.open(URL(fileURLWithPath: result.filePath)) else {
            throw BetterGICoreRPCError.socket(
                "macOS 无法打开生成的日志分析文件。")
        }
        addLog(
            .info,
            "日志分析已生成：\(result.configGroupCount) 个配置组，"
                + "\(result.logFileCount) 个日志文件。")
        return result
    }

    func openLogParseCookieHelp() async throws {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        let path = try await supervisor.logParseCookieHelpPath()
        guard NSWorkspace.shared.open(URL(fileURLWithPath: path)) else {
            throw BetterGICoreRPCError.socket(
                "macOS 无法打开锄地统计说明。")
        }
    }

    func saveProjectCommonSettings(_ settings: BetterGIProjectCommonSettings) async throws {
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else {
            throw BetterGICoreRPCError.socket("Core or selected script group is unavailable.")
        }
        try await supervisor.saveProjectCommonSettings(groupName: group.name, settings: settings)
        await loadSchedulerGroupsFromCore()
    }

    func loadProjectCustomSettings(_ projectIndex: Int) async throws -> BetterGIProjectCustomSettings {
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else {
            throw BetterGICoreRPCError.socket("Core or selected script group is unavailable.")
        }
        return try await supervisor.projectCustomSettings(groupName: group.name, projectIndex: projectIndex)
    }

    func saveProjectCustomSettings(_ settings: BetterGIProjectCustomSettings) async throws {
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else {
            throw BetterGICoreRPCError.socket("Core or selected script group is unavailable.")
        }
        try await supervisor.saveProjectCustomSettings(groupName: group.name, settings: settings)
        await loadSchedulerGroupsFromCore()
    }

    func loadSchedulerAddCandidates(type: String) async throws -> [BetterGIAddCandidate] {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.listAddCandidates(type: type)
    }

    func addSchedulerProjects(type: String, candidateIDs: [String] = [], shellCommand: String? = nil) {
        performSchedulerCatalogMutation(.add(type: type, candidateIDs: candidateIDs, shellCommand: shellCommand))
    }

    func performSchedulerCatalogMutation(_ mutation: BetterGISchedulerCatalogMutation) {
        guard currentSchedulerProjectID == nil else {
            addLog(.error, "Cannot edit scheduler group while it is running.")
            return
        }
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else {
            addLog(.error, "Cannot edit scheduler group: Core or selected group is unavailable.")
            return
        }
        Task { [weak self] in
            do {
                try await supervisor.mutateSchedulerCatalog(groupName: group.name, mutation: mutation)
                await self?.loadSchedulerGroupsFromCore()
            } catch { self?.addLog(.error, "Scheduler edit failed: \(error.localizedDescription)") }
        }
    }

    func openSchedulerProjectLocation(projectIndex: Int) {
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else { return }
        Task { [weak self] in
            do {
                let path = try await supervisor.projectLocation(groupName: group.name, projectIndex: projectIndex)
                guard NSWorkspace.shared.open(URL(fileURLWithPath: path)) else {
                    throw BetterGICoreRPCError.socket("Finder could not open the project directory.")
                }
            } catch { self?.addLog(.error, "Open project directory failed: \(error.localizedDescription)") }
        }
    }

    func openScriptProjectRootLocation() {
        guard let supervisor = betterGICoreSupervisor else {
            addLog(.error, "Open script directory failed: BetterGI Core is unavailable.")
            return
        }
        Task { [weak self] in
            do {
                let path = try await supervisor.scriptProjectRootLocation()
                guard NSWorkspace.shared.open(URL(fileURLWithPath: path)) else {
                    throw BetterGICoreRPCError.socket("Finder could not open the script directory.")
                }
            } catch {
                self?.addLog(.error, "Open script directory failed: \(error.localizedDescription)")
            }
        }
    }

    func openSoloTaskScriptDirectory(path: String) {
        guard !path.isEmpty else {
            addLog(.error, "打开脚本目录失败：Core 未返回目录路径。")
            return
        }
        guard NSWorkspace.shared.open(URL(fileURLWithPath: path)) else {
            addLog(.error, "打开脚本目录失败：Finder 无法打开该目录。")
            return
        }
        addLog(.info, "已打开自动战斗脚本目录。")
    }

    func loadScriptRepositoryState() async throws -> BetterGIScriptRepositoryState {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.scriptRepositoryState()
    }

    func updateScriptRepository(channel: String, url: String) async throws -> BetterGIScriptRepositoryUpdateResult {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        let result = try await supervisor.updateScriptRepository(channel: channel, url: url)
        addLog(.info, result.status == "alreadyUpToDate" ? "脚本仓库已是最新。" : "脚本仓库更新完成。")
        return result
    }

    func updateSubscribedScripts(
        channel: String,
        url: String
    ) async throws -> BetterGIScriptRepositoryBatchUpdateResult {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        let result = try await supervisor.updateSubscribedScripts(channel: channel, url: url)
        await loadSchedulerGroupsFromCore()
        addLog(
            result.failureCount == 0 ? .info : .warn,
            "订阅更新完成：成功 \(result.successCount) 项，失败 \(result.failureCount) 项。"
        )
        return result
    }

    func resetScriptRepository() async throws {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        try await supervisor.resetScriptRepository()
        addLog(.info, "脚本仓库已重置。")
    }

    func scriptRepositoryRepoJSON() async throws -> String {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.scriptRepositoryRepoJSON()
    }

    func scriptRepositorySubscribedPathsJSON() async throws -> String {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.scriptRepositorySubscribedPathsJSON()
    }

    func scriptRepositoryFile(path: String) async throws -> String {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.scriptRepositoryFile(path: path)
    }

    func resetScriptRepositoryUpdateFlag(path: String) async throws -> Bool {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.resetScriptRepositoryUpdateFlag(path: path)
    }

    func clearScriptRepositoryUpdateFlags() async throws -> Bool {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.clearScriptRepositoryUpdateFlags()
    }

    func scriptRepositoryGuideStatus() async throws -> Bool {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.scriptRepositoryGuideStatus()
    }

    func setScriptRepositoryGuideStatus(_ status: Bool) async throws -> Bool {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.setScriptRepositoryGuideStatus(status)
    }

    func importScriptRepositoryURI(_ uri: String) async throws -> Int {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        let count = try await supervisor.importScriptRepositoryURI(uri)
        await loadSchedulerGroupsFromCore()
        addLog(.info, "已从脚本仓库安装 \(count) 个项目。")
        return count
    }

    func refreshKeyMouseScripts() {
        Task { [weak self] in
            await self?.loadKeyMouseScriptsFromCore()
        }
    }

    private func loadKeyMouseScriptsFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            keyMouseScripts = []
            return
        }
        do {
            keyMouseScripts = try await supervisor.listKeyMouseScripts()
            keyMousePlaybackStatus = try await supervisor.keyMousePlaybackStatus()
        } catch {
            keyMouseScripts = []
            addLog(.error, "Key/mouse script catalog failed: \(error.localizedDescription)")
        }
    }

    func startKeyMouseRecording() {
        guard runtimeLifecycle == .running else {
            addLog(.error, "请先启动运行时再录制键鼠脚本。")
            return
        }
        guard keyMouseRecordingState == "idle" || keyMouseRecordingState == "failed" else {
            addLog(.warn, "键鼠录制已处于 \(keyMouseRecordingState) 状态。")
            return
        }
        keyMouseRecordingStartTask?.cancel()
        keyMouseRecordingState = "starting"
        addLog(.info, "3 秒后启动键鼠录制。")
        keyMouseRecordingStartTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .seconds(3))
                guard let self else { return }
                guard self.runtimeLifecycle == .running else {
                    throw BetterGICoreRPCError.protocolViolation("运行时已停止。")
                }
                guard self.isTargetWindowFrontmost(self.selectedWindow) else {
                    throw BetterGICoreRPCError.protocolViolation(
                        "原神窗口未处于前台，录制未启动。")
                }
                let recordingHotKey = self.hotKeyBindings.first {
                    $0.action == "recording.toggle"
                }.flatMap {
                    MacHotKeySignature.parse($0.hotKey)
                }
                try self.keyMouseEventRecorder.start(
                    targetWindow: self.selectedWindow,
                    ignoring: recordingHotKey)
                self.keyMouseRecordingState = "recording"
                self.addLog(.info, "键鼠录制已启动。")
            } catch is CancellationError {
                self?.keyMouseRecordingState = "idle"
            } catch {
                self?.keyMouseRecordingState = "failed"
                self?.addLog(.error, "键鼠录制启动失败：\(error.localizedDescription)")
            }
        }
    }

    func stopKeyMouseRecording() {
        if keyMouseRecordingState == "starting" {
            keyMouseRecordingStartTask?.cancel()
            keyMouseRecordingStartTask = nil
            keyMouseRecordingState = "idle"
            addLog(.info, "已取消键鼠录制启动。")
            return
        }
        guard keyMouseRecordingState == "recording",
              let supervisor = betterGICoreSupervisor
        else {
            addLog(.warn, "当前没有正在运行的键鼠录制。")
            return
        }
        do {
            let recording = try keyMouseEventRecorder.stop()
            keyMouseRecordingState = "saving"
            Task { [weak self] in
                do {
                    try await supervisor.saveKeyMouseRecording(recording)
                    self?.keyMouseRecordingState = "idle"
                    self?.addLog(.info, "键鼠录制已保存，共 \(recording.events.count) 个原始事件。")
                    await self?.loadKeyMouseScriptsFromCore()
                } catch {
                    self?.keyMouseRecordingState = "failed"
                    self?.addLog(.error, "键鼠录制保存失败：\(error.localizedDescription)")
                }
            }
        } catch {
            keyMouseRecordingState = "failed"
            addLog(.error, "键鼠录制停止失败：\(error.localizedDescription)")
        }
    }

    func playKeyMouseScript(_ id: String) {
        guard runtimeLifecycle == .running, let supervisor = betterGICoreSupervisor else {
            addLog(.error, "请先启动运行时再播放键鼠脚本。")
            return
        }
        keyMousePlaybackPollTask?.cancel()
        keyMousePlaybackPollTask = Task { [weak self] in
            guard let self else { return }
            do {
                self.keyMousePlaybackStatus = try await supervisor.playKeyMouseScript(id: id)
                while self.keyMousePlaybackStatus.state == "running" ||
                        self.keyMousePlaybackStatus.state == "stopping" {
                    try await Task.sleep(for: .milliseconds(250))
                    self.keyMousePlaybackStatus = try await supervisor.keyMousePlaybackStatus()
                }
                if let error = self.keyMousePlaybackStatus.error {
                    self.addLog(.error, "键鼠脚本播放失败：\(error)")
                }
            } catch is CancellationError {
                return
            } catch {
                self.addLog(.error, "键鼠脚本播放失败：\(error.localizedDescription)")
            }
        }
    }

    func stopKeyMousePlayback() {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            do {
                self?.keyMousePlaybackStatus = try await supervisor.stopKeyMouseScript()
            } catch {
                self?.addLog(.error, "停止键鼠脚本失败：\(error.localizedDescription)")
            }
        }
    }

    func renameKeyMouseScript(id: String, name: String) {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            do {
                try await supervisor.renameKeyMouseScript(id: id, name: name)
                await self?.loadKeyMouseScriptsFromCore()
            } catch {
                self?.addLog(.error, "键鼠脚本重命名失败：\(error.localizedDescription)")
            }
        }
    }

    func deleteKeyMouseScript(id: String) {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            do {
                try await supervisor.deleteKeyMouseScript(id: id)
                await self?.loadKeyMouseScriptsFromCore()
            } catch {
                self?.addLog(.error, "删除键鼠脚本失败：\(error.localizedDescription)")
            }
        }
    }

    func openKeyMouseScriptDirectory() {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            do {
                let path = try await supervisor.keyMouseScriptRootLocation()
                guard NSWorkspace.shared.open(URL(fileURLWithPath: path)) else {
                    throw BetterGICoreRPCError.socket("Finder 无法打开键鼠脚本目录。")
                }
            } catch {
                self?.addLog(.error, "打开键鼠脚本目录失败：\(error.localizedDescription)")
            }
        }
    }

    private func loadNotificationSettingsFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            notificationSettings = nil
            return
        }
        do {
            notificationSettings = try await supervisor.notificationSettings()
        } catch {
            notificationSettings = nil
            addLog(.error, "通知设置加载失败：\(error.localizedDescription)")
        }
    }

    func saveNotificationSettings(
        includeScreenShot: Bool? = nil,
        dragonEndSummaryEnabled: Bool? = nil,
        jsNotificationEnabled: Bool? = nil,
        macOSNotificationEnabled: Bool? = nil,
        selectedEventCodes: Set<String>? = nil,
        webhookEnabled: Bool? = nil,
        webhookEndpoint: String? = nil,
        webhookSendTo: String? = nil
    ) {
        guard betterGICoreSupervisor != nil,
              let current = notificationSettings
        else {
            addLog(.error, "通知设置保存失败：BetterGI Core 尚未就绪。")
            return
        }
        if macOSNotificationEnabled == true &&
            !current.macOSNotificationEnabled {
            Task { [weak self] in
                guard let self else { return }
                do {
                    let granted = try await UNUserNotificationCenter.current()
                        .requestAuthorization(options: [.alert, .sound])
                    guard granted else {
                        throw BetterGICoreRPCError.protocolViolation(
                            "macOS 通知权限未授权。")
                    }
                    self.applyNotificationSettingsUpdate(
                        includeScreenShot: includeScreenShot,
                        dragonEndSummaryEnabled: dragonEndSummaryEnabled,
                        jsNotificationEnabled: jsNotificationEnabled,
                        macOSNotificationEnabled: macOSNotificationEnabled,
                        selectedEventCodes: selectedEventCodes,
                        webhookEnabled: webhookEnabled,
                        webhookEndpoint: webhookEndpoint,
                        webhookSendTo: webhookSendTo)
                } catch {
                    self.notificationTestStatus = error.localizedDescription
                    self.addLog(
                        .error,
                        "macOS 通知授权失败：\(error.localizedDescription)")
                }
            }
            return
        }
        applyNotificationSettingsUpdate(
            includeScreenShot: includeScreenShot,
            dragonEndSummaryEnabled: dragonEndSummaryEnabled,
            jsNotificationEnabled: jsNotificationEnabled,
            macOSNotificationEnabled: macOSNotificationEnabled,
            selectedEventCodes: selectedEventCodes,
            webhookEnabled: webhookEnabled,
            webhookEndpoint: webhookEndpoint,
            webhookSendTo: webhookSendTo)
    }

    private func applyNotificationSettingsUpdate(
        includeScreenShot: Bool?,
        dragonEndSummaryEnabled: Bool?,
        jsNotificationEnabled: Bool?,
        macOSNotificationEnabled: Bool?,
        selectedEventCodes: Set<String>?,
        webhookEnabled: Bool?,
        webhookEndpoint: String?,
        webhookSendTo: String?
    ) {
        guard let supervisor = betterGICoreSupervisor,
              let current = notificationSettings
        else {
            return
        }
        let eventSubscribe = selectedEventCodes.map { selectedCodes in
            current.events
                .filter { selectedCodes.contains($0.code) }
                .map(\.code)
                .joined(separator: ",")
        } ?? current.notificationEventSubscribe
        let next = BetterGINotificationSettings(
            includeScreenShot:
                includeScreenShot ?? current.includeScreenShot,
            dragonEndSummaryEnabled:
                dragonEndSummaryEnabled ?? current.dragonEndSummaryEnabled,
            jsNotificationEnabled:
                jsNotificationEnabled ?? current.jsNotificationEnabled,
            macOSNotificationEnabled:
                macOSNotificationEnabled ?? current.macOSNotificationEnabled,
            notificationEventSubscribe: eventSubscribe,
            events: current.events.map { event in
                BetterGINotificationEvent(
                    code: event.code,
                    displayName: event.displayName,
                    selected:
                        selectedEventCodes?.contains(event.code)
                        ?? event.selected)
            },
            webhookEnabled:
                webhookEnabled ?? current.webhookEnabled,
            webhookEndpoint:
                webhookEndpoint ?? current.webhookEndpoint,
            webhookSendTo:
                webhookSendTo ?? current.webhookSendTo,
            channels: current.channels)
        notificationSettingsSaveRevision += 1
        let revision = notificationSettingsSaveRevision
        notificationSettings = next
        notificationSettingsSaveTask?.cancel()
        notificationSettingsSaveTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(250))
            } catch {
                return
            }
            guard let self else { return }
            do {
                let saved = try await supervisor.saveNotificationSettings(next)
                if revision == self.notificationSettingsSaveRevision {
                    self.notificationSettings = saved
                    self.notificationTestStatus = ""
                }
            } catch {
                if revision == self.notificationSettingsSaveRevision {
                    await self.loadNotificationSettingsFromCore()
                }
                self.addLog(
                    .error,
                    "通知设置保存失败：\(error.localizedDescription)")
            }
        }
    }

    func saveNotificationChannel(
        channelID: String,
        enabled: Bool? = nil,
        fieldID: String? = nil,
        value: BetterGINotificationFieldValue? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor,
              let current = notificationSettings,
              let channel = current.channels.first(where: {
                  $0.id == channelID
              })
        else {
            addLog(.error, "通知通道保存失败：BetterGI Core 尚未就绪。")
            return
        }
        let nextChannel = BetterGINotificationChannel(
            id: channel.id,
            title: channel.title,
            subtitle: channel.subtitle,
            enabledField: channel.enabledField,
            enabled: enabled ?? channel.enabled,
            fields: channel.fields.map { field in
                guard field.id == fieldID, let value else {
                    return field
                }
                return BetterGINotificationField(
                    id: field.id,
                    label: field.label,
                    kind: field.kind,
                    placeholder: field.placeholder,
                    options: field.options,
                    value: value)
            })
        notificationSettings = BetterGINotificationSettings(
            includeScreenShot: current.includeScreenShot,
            dragonEndSummaryEnabled: current.dragonEndSummaryEnabled,
            jsNotificationEnabled: current.jsNotificationEnabled,
            macOSNotificationEnabled: current.macOSNotificationEnabled,
            notificationEventSubscribe:
                current.notificationEventSubscribe,
            events: current.events,
            webhookEnabled:
                nextChannel.id == "webhook"
                ? nextChannel.enabled
                : current.webhookEnabled,
            webhookEndpoint:
                nextChannel.id == "webhook"
                ? nextChannel.stringValue("webhookEndpoint")
                : current.webhookEndpoint,
            webhookSendTo:
                nextChannel.id == "webhook"
                ? nextChannel.stringValue("webhookSendTo")
                : current.webhookSendTo,
            channels: current.channels.map {
                $0.id == nextChannel.id ? nextChannel : $0
            })
        let revision =
            (notificationChannelSaveRevisions[channelID] ?? 0) + 1
        notificationChannelSaveRevisions[channelID] = revision
        notificationChannelSaveTasks[channelID]?.cancel()
        notificationChannelSaveTasks[channelID] = Task { [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(250))
            } catch {
                return
            }
            guard let self else { return }
            do {
                let saved = try await supervisor.saveNotificationChannel(
                    nextChannel)
                guard self.notificationChannelSaveRevisions[channelID] ==
                        revision,
                      let savedChannel = saved.channels.first(where: {
                          $0.id == channelID
                      }),
                      let latest = self.notificationSettings
                else {
                    return
                }
                self.notificationSettings = BetterGINotificationSettings(
                    includeScreenShot: latest.includeScreenShot,
                    dragonEndSummaryEnabled: latest.dragonEndSummaryEnabled,
                    jsNotificationEnabled:
                        latest.jsNotificationEnabled,
                    macOSNotificationEnabled:
                        latest.macOSNotificationEnabled,
                    notificationEventSubscribe:
                        latest.notificationEventSubscribe,
                    events: latest.events,
                    webhookEnabled:
                        channelID == "webhook"
                        ? savedChannel.enabled
                        : latest.webhookEnabled,
                    webhookEndpoint:
                        channelID == "webhook"
                        ? savedChannel.stringValue("webhookEndpoint")
                        : latest.webhookEndpoint,
                    webhookSendTo:
                        channelID == "webhook"
                        ? savedChannel.stringValue("webhookSendTo")
                        : latest.webhookSendTo,
                    channels: latest.channels.map {
                        $0.id == channelID ? savedChannel : $0
                    })
                self.notificationTestStatus = ""
            } catch {
                if self.notificationChannelSaveRevisions[channelID] ==
                    revision {
                    await self.loadNotificationSettingsFromCore()
                }
                self.addLog(
                    .error,
                    "通知通道保存失败：\(error.localizedDescription)")
            }
        }
    }

    func setNotificationEvent(_ code: String, selected: Bool) {
        guard let settings = notificationSettings else { return }
        var selectedCodes = Set(
            settings.events.filter(\.selected).map(\.code))
        if selected {
            selectedCodes.insert(code)
        } else {
            selectedCodes.remove(code)
        }
        saveNotificationSettings(selectedEventCodes: selectedCodes)
    }

    func setAllNotificationEvents(selected: Bool) {
        guard let settings = notificationSettings else { return }
        saveNotificationSettings(
            selectedEventCodes:
                selected ? Set(settings.events.map(\.code)) : [])
    }

    func sendTestNotification(channel: String) {
        guard let supervisor = betterGICoreSupervisor else { return }
        notificationTestStatus = "正在发送"
        Task { [weak self] in
            do {
                try await supervisor.testNotification(channel: channel)
                let channelName =
                    channel == "native"
                    ? "系统通知"
                    : self?.notificationSettings?.channels.first(where: {
                        $0.id == channel
                    })?.title ?? channel
                self?.notificationTestStatus = "\(channelName)发送成功"
            } catch {
                self?.notificationTestStatus = error.localizedDescription
                self?.addLog(.error, "测试通知失败：\(error.localizedDescription)")
            }
        }
    }

    func startNotificationBinding(channel: String) {
        guard let supervisor = betterGICoreSupervisor else { return }
        notificationBindingTask?.cancel()
        notificationBindingTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(350))
                guard !Task.isCancelled else { return }
                var status = try await supervisor.startNotificationBinding(channel: channel)
                self?.notificationBindingStatus = status
                var openedQRCodeURL = ""
                while !status.completed && !Task.isCancelled {
                    if !status.qrCodeURL.isEmpty,
                       status.qrCodeURL != openedQRCodeURL,
                       let url = URL(string: status.qrCodeURL) {
                        openedQRCodeURL = status.qrCodeURL
                        NSWorkspace.shared.open(url)
                    }
                    try await Task.sleep(for: .milliseconds(500))
                    status = try await supervisor.notificationBindingStatus()
                    self?.notificationBindingStatus = status
                }
                if status.succeeded {
                    await self?.loadNotificationSettingsFromCore()
                }
            } catch is CancellationError {
                return
            } catch {
                self?.addLog(.error, "通知绑定失败：\(error.localizedDescription)")
            }
        }
    }

    func cancelNotificationBinding() {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            do {
                self?.notificationBindingStatus =
                    try await supervisor.cancelNotificationBinding()
            } catch {
                self?.addLog(.error, "取消通知绑定失败：\(error.localizedDescription)")
            }
        }
    }

    private func loadMacroSettingsFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            macroSettings = nil
            return
        }
        do {
            macroSettings = try await supervisor.macroSettings()
            refreshAuxiliaryControlMonitor()
        } catch {
            macroSettings = nil
            addLog(.error, "辅助操控设置加载失败：\(error.localizedDescription)")
        }
    }

    private func loadHotKeySettingsFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            hotKeyBindings = []
            hotKeyMonitor.stop()
            return
        }
        do {
            hotKeyBindings = try await supervisor.hotKeyBindings()
            hotKeyStatusMessage = ""
            refreshHotKeyMonitor()
        } catch {
            hotKeyBindings = []
            hotKeyMonitor.stop()
            addLog(.error, "快捷键设置加载失败：\(error.localizedDescription)")
        }
    }

    private func loadKeyBindingSettingsFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            keyBindingSettings = nil
            keyBindings = .bgiDefault
            return
        }
        do {
            applyKeyBindingSettings(
                try await supervisor.keyBindingSettings())
        } catch {
            keyBindingSettings = nil
            keyBindings = .bgiDefault
            addLog(
                .error,
                "按键绑定设置加载失败：\(error.localizedDescription)")
        }
    }

    func setGlobalKeyMappingEnabled(_ enabled: Bool) {
        guard let current = keyBindingSettings else { return }
        saveKeyBindingSettings(BetterGIKeyBindingSettings(
            globalKeyMappingEnabled: enabled,
            bindings: current.bindings,
            options: current.options))
    }

    func setGameKeyBinding(_ binding: BetterGIKeyBinding, value: Int) {
        guard let current = keyBindingSettings,
              let option = current.options.first(where: {
                  $0.value == value
              })
        else {
            return
        }
        let bindings = current.bindings.map { item in
            guard item.id == binding.id else { return item }
            return BetterGIKeyBinding(
                id: item.id,
                category: item.category,
                actionName: item.actionName,
                value: option.value,
                displayValue: option.displayName,
                supported: true)
        }
        saveKeyBindingSettings(BetterGIKeyBindingSettings(
            globalKeyMappingEnabled:
                current.globalKeyMappingEnabled,
            bindings: bindings,
            options: current.options))
    }

    private func saveKeyBindingSettings(
        _ settings: BetterGIKeyBindingSettings
    ) {
        guard let supervisor = betterGICoreSupervisor else {
            addLog(
                .error,
                "按键绑定设置保存失败：BetterGI Core 尚未就绪。")
            return
        }
        keyBindingSettingsSaveRevision += 1
        let revision = keyBindingSettingsSaveRevision
        applyKeyBindingSettings(settings)
        Task { [weak self] in
            guard let self else { return }
            do {
                let saved = try await supervisor.saveKeyBindingSettings(
                    settings)
                guard revision == self.keyBindingSettingsSaveRevision
                else {
                    return
                }
                self.applyKeyBindingSettings(saved)
                await self.loadMacroSettingsFromCore()
            } catch {
                if revision == self.keyBindingSettingsSaveRevision {
                    await self.loadKeyBindingSettingsFromCore()
                    await self.loadMacroSettingsFromCore()
                }
                self.addLog(
                    .error,
                    "按键绑定设置保存失败：\(error.localizedDescription)")
            }
        }
    }

    private func applyKeyBindingSettings(
        _ settings: BetterGIKeyBindingSettings
    ) {
        keyBindingSettings = settings
        let mapped = settings.bindings.reduce(
            into: [GIAction: KeyID]()
        ) { result, binding in
            guard let action = GIAction(rawValue: binding.id),
                  let key = KeyID(windowsVirtualKey: binding.value)
            else {
                return
            }
            result[action] = key
        }
        keyBindings = KeyBindingsConfig(
            globalKeyMappingEnabled:
                settings.globalKeyMappingEnabled,
            bindings: mapped)
    }

    func beginHotKeyCapture(_ binding: BetterGIHotKeyBinding) {
        do {
            try hotKeyMonitor.beginCapture(
                id: binding.id, hotKeyType: binding.hotKeyType)
            hotKeyCaptureID = binding.id
            hotKeyStatusMessage = "请按下新的快捷键；Delete、Backspace 或 Escape 清除。"
        } catch {
            hotKeyCaptureID = nil
            hotKeyStatusMessage = error.localizedDescription
            addLog(.error, "快捷键录入启动失败：\(error.localizedDescription)")
        }
    }

    func cancelHotKeyCapture() {
        hotKeyMonitor.cancelCapture()
        hotKeyCaptureID = nil
        hotKeyStatusMessage = ""
    }

    func clearHotKey(_ binding: BetterGIHotKeyBinding) {
        saveHotKeyBinding(binding, hotKey: "", hotKeyType: binding.hotKeyType)
    }

    func switchHotKeyType(_ binding: BetterGIHotKeyBinding) {
        guard !binding.isHold else { return }
        let nextType = binding.hotKeyType == "GlobalRegister"
            ? "KeyboardMonitor"
            : "GlobalRegister"
        saveHotKeyBinding(binding, hotKey: "", hotKeyType: nextType)
    }

    private func completeHotKeyCapture(
        id: String,
        value: String?,
        error: String?
    ) {
        guard hotKeyCaptureID == id,
              let binding = hotKeyBindings.first(where: { $0.id == id })
        else {
            return
        }
        if let error {
            hotKeyStatusMessage = error
            return
        }
        guard let value else { return }
        hotKeyCaptureID = nil
        hotKeyStatusMessage = ""
        saveHotKeyBinding(
            binding, hotKey: value, hotKeyType: binding.hotKeyType)
    }

    private func saveHotKeyBinding(
        _ binding: BetterGIHotKeyBinding,
        hotKey: String,
        hotKeyType: String
    ) {
        guard let supervisor = betterGICoreSupervisor else {
            addLog(.error, "快捷键设置保存失败：BetterGI Core 尚未就绪。")
            return
        }
        hotKeySettingsSaveRevision += 1
        let revision = hotKeySettingsSaveRevision
        hotKeyBindings = hotKeyBindings.map { item in
            if item.id == binding.id {
                return BetterGIHotKeyBinding(
                    id: item.id, category: item.category,
                    functionName: item.functionName, hotKey: hotKey,
                    hotKeyType: hotKeyType, action: item.action,
                    executionOwner: item.executionOwner,
                    isHold: item.isHold,
                    dispatchOnPress: item.dispatchOnPress,
                    dispatchOnRelease: item.dispatchOnRelease)
            }
            if !hotKey.isEmpty,
               item.hotKey.caseInsensitiveCompare(hotKey) == .orderedSame {
                return BetterGIHotKeyBinding(
                    id: item.id, category: item.category,
                    functionName: item.functionName, hotKey: "",
                    hotKeyType: item.hotKeyType, action: item.action,
                    executionOwner: item.executionOwner,
                    isHold: item.isHold,
                    dispatchOnPress: item.dispatchOnPress,
                    dispatchOnRelease: item.dispatchOnRelease)
            }
            return item
        }
        refreshHotKeyMonitor()
        Task { [weak self] in
            guard let self else { return }
            do {
                let saved = try await supervisor.saveHotKeyBinding(
                    id: binding.id, hotKey: hotKey, hotKeyType: hotKeyType)
                if revision == self.hotKeySettingsSaveRevision {
                    self.hotKeyBindings = saved
                    self.refreshHotKeyMonitor()
                }
            } catch {
                if revision == self.hotKeySettingsSaveRevision {
                    await self.loadHotKeySettingsFromCore()
                }
                self.addLog(.error, "快捷键设置保存失败：\(error.localizedDescription)")
            }
        }
    }

    private func refreshHotKeyMonitor() {
        do {
            try hotKeyMonitor.update(
                bindings: hotKeyBindings,
                targetProcessID:
                    isWindowValid && !selectedWindow.isSynthetic
                    ? selectedWindow.ownerPID
                    : nil,
                runtimeActive: runtimeLifecycle == .running)
            hotKeyMonitorErrorLogged = false
        } catch {
            if !hotKeyMonitorErrorLogged {
                addLog(.error, "快捷键监听启动失败：\(error.localizedDescription)")
                hotKeyMonitorErrorLogged = true
            }
        }
    }

    private func handleHotKey(
        _ binding: BetterGIHotKeyBinding,
        isDown: Bool
    ) {
        if binding.executionOwner == "core" {
            guard let supervisor = betterGICoreSupervisor else { return }
            Task { [weak self] in
                do {
                    let state = try await supervisor.invokeHotKey(
                        id: binding.id,
                        isDown: isDown)
                    self?.hotKeyStatusMessage =
                        state.map { "\(binding.functionName)：\($0)" } ?? binding.functionName
                    await self?.loadTriggerStatesFromCore()
                    await self?.loadSoloTasksFromCore()
                } catch {
                    self?.addLog(
                        .error,
                        "快捷键「\(binding.functionName)」执行失败：\(error.localizedDescription)")
                }
            }
            return
        }

        guard isDown else { return }
        switch binding.action {
        case "runtime.toggle":
            toggleRuntime()
        case "overlay.log.toggle":
            showOverlayLogBox.toggle()
            showOverlayStatus = showOverlayLogBox
        case "overlay.metrics.toggle":
            showOverlayMetrics.toggle()
        case "recording.toggle":
            if keyMouseRecordingState == "recording" ||
                keyMouseRecordingState == "starting" {
                stopKeyMouseRecording()
            } else {
                startKeyMouseRecording()
            }
        default:
            addLog(
                .error,
                "快捷键「\(binding.functionName)」没有可用的平台动作。")
        }
    }

    func saveMacroSettings(
        fEnabled: Bool? = nil,
        fInterval: Int? = nil,
        spaceEnabled: Bool? = nil,
        spaceInterval: Int? = nil,
        runaroundMouseXInterval: Int? = nil,
        runaroundInterval: Int? = nil,
        enhanceWaitDelay: Int? = nil,
        combatMacroEnabled: Bool? = nil,
        combatMacroHotkeyMode: String? = nil,
        combatMacroPriority: Int? = nil,
        oneKeyClaimRewardHotkeyMode: String? = nil,
        oneKeyClaimRewardScrollDownEnabled: Bool? = nil,
        oneKeyClaimRewardScrollDownAmount: Int? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor, let current = macroSettings else {
            addLog(.error, "辅助操控设置保存失败：BetterGI Core 尚未就绪。")
            return
        }
        let next = BetterGIMacroSettings(
            fPressHoldToContinuationEnabled:
                fEnabled ?? current.fPressHoldToContinuationEnabled,
            fFireInterval: fInterval ?? current.fFireInterval,
            spacePressHoldToContinuationEnabled:
                spaceEnabled ?? current.spacePressHoldToContinuationEnabled,
            spaceFireInterval: spaceInterval ?? current.spaceFireInterval,
            runaroundMouseXInterval:
                runaroundMouseXInterval ?? current.runaroundMouseXInterval,
            runaroundInterval:
                runaroundInterval ?? current.runaroundInterval,
            enhanceWaitDelay:
                enhanceWaitDelay ?? current.enhanceWaitDelay,
            combatMacroEnabled:
                combatMacroEnabled ?? current.combatMacroEnabled,
            combatMacroHotkeyMode:
                combatMacroHotkeyMode
                    ?? current.combatMacroHotkeyMode,
            combatMacroHotkeyModeOptions:
                current.combatMacroHotkeyModeOptions,
            combatMacroPriority:
                combatMacroPriority ?? current.combatMacroPriority,
            oneKeyClaimRewardHotkeyMode:
                oneKeyClaimRewardHotkeyMode
                    ?? current.oneKeyClaimRewardHotkeyMode,
            oneKeyClaimRewardHotkeyModeOptions:
                current.oneKeyClaimRewardHotkeyModeOptions,
            oneKeyClaimRewardHoldMode:
                current.oneKeyClaimRewardHoldMode,
            oneKeyClaimRewardScrollDownEnabled:
                oneKeyClaimRewardScrollDownEnabled
                    ?? current.oneKeyClaimRewardScrollDownEnabled,
            oneKeyClaimRewardScrollDownAmount:
                oneKeyClaimRewardScrollDownAmount
                    ?? current.oneKeyClaimRewardScrollDownAmount,
            pickUpOrInteractKey: current.pickUpOrInteractKey,
            jumpKey: current.jumpKey)
        macroSettingsSaveRevision += 1
        let revision = macroSettingsSaveRevision
        macroSettings = next
        refreshAuxiliaryControlMonitor()
        Task { [weak self] in
            guard let self else { return }
            do {
                let saved = try await supervisor.saveMacroSettings(next)
                if revision == self.macroSettingsSaveRevision {
                    self.macroSettings = saved
                    self.refreshAuxiliaryControlMonitor()
                }
            } catch {
                if revision == self.macroSettingsSaveRevision {
                    await self.loadMacroSettingsFromCore()
                }
                self.addLog(.error, "辅助操控设置保存失败：\(error.localizedDescription)")
            }
        }
    }

    func openAvatarMacroConfiguration() {
        guard let supervisor = betterGICoreSupervisor else {
            addLog(.error, "打开角色宏配置失败：BetterGI Core 尚未就绪。")
            return
        }
        Task { [weak self] in
            do {
                let path = try await supervisor.avatarMacroLocation()
                guard NSWorkspace.shared.open(URL(fileURLWithPath: path)) else {
                    throw BetterGICoreRPCError.socket(
                        "系统无法打开角色宏配置文件。")
                }
            } catch {
                self?.addLog(
                    .error,
                    "打开角色宏配置失败：\(error.localizedDescription)")
            }
        }
    }

    private func refreshAuxiliaryControlMonitor() {
        guard runtimeLifecycle == .running,
              let settings = macroSettings,
              settings.fPressHoldToContinuationEnabled ||
                settings.spacePressHoldToContinuationEnabled,
              isWindowValid,
              !selectedWindow.isSynthetic
        else {
            stopAuxiliaryControlMonitor()
            return
        }
        do {
            try auxiliaryControlMonitor.start(targetProcessID: selectedWindow.ownerPID)
        } catch {
            addLog(.error, "辅助操控键盘监听启动失败：\(error.localizedDescription)")
        }
    }

    private func stopAuxiliaryControlMonitor() {
        auxiliaryControlMonitor.stop()
    }

    private func handleAuxiliaryControlKey(_ key: KeyCode, isDown: Bool) {
        guard let settings = macroSettings,
              let supervisor = betterGICoreSupervisor
        else {
            return
        }
        let control: String
        if key == settings.pickUpOrInteractKey {
            control = "pickUpOrInteract"
        } else if key == settings.jumpKey {
            control = "jump"
        } else {
            return
        }
        Task { [weak self] in
            do {
                _ = try await supervisor.sendAuxiliaryControlEdge(
                    control: control,
                    isDown: isDown)
            } catch {
                self?.addLog(
                    .error,
                    "辅助操控输入转发失败：\(error.localizedDescription)")
            }
        }
    }

    func exportMergedSchedulerPathing() {
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else { return }
        Task { [weak self] in
            do {
                let result = try await supervisor.exportMergedPathing(groupName: group.name)
                guard result.count > 0 else {
                    self?.addLog(.info, "当前配置组没有可导出的地图追踪任务。")
                    return
                }
                guard NSWorkspace.shared.open(URL(fileURLWithPath: result.path)) else {
                    throw BetterGICoreRPCError.socket("Finder could not open the export directory.")
                }
                self?.addLog(.info, "已导出 \(result.count) 个地图追踪任务。")
            } catch {
                self?.addLog(.error, "Export merged pathing failed: \(error.localizedDescription)")
            }
        }
    }

    func applyCoreOverlayCommand(_ parameters: [String: Any]) throws {
        let previousBigMapState = coreOverlayStore.state.isInBigMapUI
        try coreOverlayStore.apply(parameters: parameters)
        if parameters["operation"] as? String == "setMapPointData" {
            NSLog("BetterGI MapMask received point data: %d", coreOverlayStore.state.mapPoints.count)
        }
        if previousBigMapState != coreOverlayStore.state.isInBigMapUI {
            NSLog("BetterGI MapMask big-map state: %@", coreOverlayStore.state.isInBigMapUI.description)
        }
        if !coreOverlayStore.state.isInBigMapUI {
            isMapMaskPickerOpen = false
            closeMapMaskPointDetail()
        }
    }

    func loadSelectedGroupConfig() async throws -> BetterGIGroupConfigSettings {
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else {
            throw BetterGICoreRPCError.socket("Core or selected script group is unavailable.")
        }
        return try await supervisor.groupConfig(groupName: group.name)
    }

    func saveSelectedGroupConfig(_ settings: BetterGIGroupConfigSettings) async throws {
        guard let supervisor = betterGICoreSupervisor, let group = selectedSchedulerGroup else {
            throw BetterGICoreRPCError.socket("Core or selected script group is unavailable.")
        }
        try await supervisor.saveGroupConfig(groupName: group.name, settings: settings)
        await loadSchedulerGroupsFromCore()
    }

    private func startBetterGICore() async {
        guard !coreStartupInFlight else { return }
        NSLog("BetterGI Core startup entered")
        coreStartupInFlight = true
        coreStatus = .starting
        coreArtifactProgress = nil
        defer { coreStartupInFlight = false }
        do {
            NSLog("BetterGI Core supervisor resolving packaged executable")
            let supervisor = try BetterGICoreProcessSupervisor(store: runtimeResourceStore)
            corePlatformGeneration &+= 1
            let adapter = BetterGICorePlatformAdapter(appState: self)
            let handshake = try await supervisor.start(
                progressHandler: { [weak self] phase in
                    Task { @MainActor in self?.handleCoreStartupPhase(phase) }
                },
                logHandler: { [weak self] line in
                    Task { @MainActor in self?.addLog(.info, "Core: \(line)") }
                },
                platformHandler: { method, parameters in
                    try adapter.handle(method: method, parameters: parameters)
                }
            )
            betterGICoreSupervisor = supervisor
            NSLog("BetterGI Core supervisor connected")
            coreStatus = .ok
            addLog(.info, "BetterGI Core \(handshake.runtimeVersion) connected (\(handshake.architecture))")
            await loadTriggerStatesFromCore()
            await loadCommonSettingsFromCore()
            startScriptRepositoryAutoUpdateIfNeeded()
            await loadSoloTasksFromCore()
            await loadSchedulerGroupsFromCore()
            await synchronizeSchedulerStatusFromCore()
            await loadOneDragonConfigsFromCore()
            await synchronizeOneDragonStatusFromCore()
            await loadScriptProjectsFromCore()
            await loadPathingEntriesFromCore()
            await loadMusicStateFromCore()
            await loadKeyMouseScriptsFromCore()
            await loadNotificationSettingsFromCore()
            await loadMacroSettingsFromCore()
            await loadHotKeySettingsFromCore()
            await loadKeyBindingSettingsFromCore()
            attemptAutoStartRuntime()
        } catch {
            NSLog("BetterGI Core startup failed: %@", error.localizedDescription)
            betterGICoreSupervisor = nil
            coreStatus = .error
            setCoreCatalogUnavailable(error)
            addLog(.error, "BetterGI Core startup failed: \(error.localizedDescription)")
        }
    }

    private func handleCoreStartupPhase(_ phase: BetterGICoreProcessSupervisor.StartupPhase) {
        switch phase {
        case .starting, .waitingForSocket:
            coreStatus = .starting
        case .provisioning:
            coreStatus = .provisioning
        case .artifactProgress(let progress):
            coreStatus = .provisioning
            coreArtifactProgress = progress.phase == "completed" ? nil : progress
        case .ready:
            coreStatus = .ok
            coreArtifactProgress = nil
        case .failed(let message):
            coreStatus = .error
            coreArtifactProgress = nil
            addLog(.error, message)
        }
    }

    func startRuntime() {
        guard !runtimeLifecycle.isTransitioning else {
            runtimeLifecycleMessage = "运行时正在\(runtimeLifecycle == .starting ? "启动" : "停止")，请稍候。"
            addLog(.warn, "Runtime request ignored while lifecycle is \(runtimeLifecycle.rawValue).")
            return
        }
        guard runtimeLifecycle != .running else {
            runtimeLifecycleMessage = "运行时已经启动。"
            addLog(.info, "BetterGI runtime is already running.")
            return
        }
        refreshPermissionStatus()
        guard screenCapturePermissionGranted, (selectedWindow.isHostedCloud || accessibilityPermissionGranted) else {
            runtimeLifecycle = .failed
            runtimeLifecycleMessage = "无法启动：请先授予屏幕录制和辅助功能权限。"
            appStatus = .error
            addLog(.error, "Cannot start runtime: grant Screen Recording and Accessibility in the macOS permissions section.")
            return
        }
        guard isWindowValid, !selectedWindow.isSynthetic else {
            runtimeLifecycle = .failed
            runtimeLifecycleMessage = "无法启动：没有选中真实、可见的原神窗口。"
            appStatus = .error
            addLog(.error, "Cannot start runtime: no real on-screen game window is selected.")
            return
        }
        guard !changingCloudTarget, !pendingCloudClose else { return }
        if selectedWindow.isHostedCloud, !cloudGameReady {
            runtimeLifecycleMessage = "请先在云原神窗口内进入游戏，等待视频与输入 SDK 就绪。"
            return
        }
        runtimeLifecycle = .starting
        runtimeLifecycleMessage = "正在启动 BetterGI Core 与截图器..."
        Task { [weak self] in
            guard let self else { return }
            if self.betterGICoreSupervisor == nil {
                if self.coreStartupInFlight, let startupTask = self.coreStartupTask {
                    await startupTask.value
                } else {
                    await self.startBetterGICore()
                }
            }
            guard let supervisor = self.betterGICoreSupervisor, self.coreStatus == .ok else {
                self.runtimeLifecycle = .failed
                self.runtimeLifecycleMessage = "无法启动：BetterGI Core 尚未就绪。"
                self.appStatus = .error
                self.addLog(.error, "Cannot start runtime: BetterGI Core is not ready.")
                self.finishCloudClose()
                return
            }
            do {
                if self.selectedWindow.isHostedCloud {
                    guard let host = self.cloudWebHost, host.verifyReady(), !self.pendingCloudClose else { throw CloudWebInputError.unavailable }
                    host.focus()
                    try await host.bridge.beginSession()
                }
                try await supervisor.startRuntime()
                _ = try await self.captureFrameForBetterGICore()
                if self.selectedWindow.isHostedCloud {
                    guard !self.pendingCloudClose, self.cloudWebHost?.verifyReady() == true,
                          self.cloudWebHost?.isForeground == true else { throw CloudWebInputError.unavailable }
                }
                if self.showHUDOnStart {
                    self.isHUDVisible = true
                }
                self.runtimeGeometryPixelSize = self.selectedWindow.capturePixelSize
                self.runtimeTargetProcessID = self.selectedWindow.ownerPID
                self.runtimeLifecycle = .running
                self.runtimeLifecycleMessage = "运行时已启动，截图器正在持续捕获。"
                self.appStatus = .running
                self.refreshAuxiliaryControlMonitor()
                self.addLog(.info, "BetterGI runtime started with a verified ScreenCaptureKit frame.")
                await self.waitForCommandLineScriptRepositoryUpdateIfNeeded()
                self.attemptRelativeMouseDiagnostic()
                self.attemptAutoContinueSchedulerProgress()
                self.attemptAutoStartSchedulerGroups()
            } catch {
                try? await supervisor.stopRuntime()
                if self.selectedWindow.isHostedCloud { await self.cloudWebHost?.bridge.releaseAndSuspend() }
                await self.frameProvider.stopCapture()
                self.captureStatus = .error
                self.runtimeLifecycle = .failed
                self.runtimeLifecycleMessage = "无法启动：\(error.localizedDescription)"
                self.appStatus = .error
                self.addLog(.error, "Cannot start runtime: \(error.localizedDescription)")
                self.finishCloudClose()
            }
        }
    }

    func refreshPermissionStatus() {
        applyScreenCaptureAuthorizationState(screenCapturePermissionCoordinator.refresh())
        accessibilityPermissionGranted = MacGIPermissionRequester.accessibilityGranted
    }

    func updateGameWindowFocus(frontmostPID: pid_t?) {
        frontmostApplicationPID = frontmostPID
        let gameIsFrontmost = isWindowValid
            && !selectedWindow.isSynthetic
            && frontmostPID == selectedWindow.ownerPID
            && (!selectedWindow.isHostedCloud || NSApp.keyWindow?.windowNumber == Int(selectedWindow.id))
        if isGameWindowFrontmost != gameIsFrontmost {
            isGameWindowFrontmost = gameIsFrontmost
            if !gameIsFrontmost, selectedWindow.isHostedCloud, runtimeLifecycle == .running {
                cloudWebHost?.bridge.suspend()
                stopRuntime()
            }
        }
        recomputeHUDPresentation()
    }

    func refreshGameWindowFocus() {
        updateGameWindowFocus(
            frontmostPID: NSWorkspace.shared.frontmostApplication?.processIdentifier)
    }

    private func recomputeHUDPresentation() {
        let shouldPresent = HUDPresentationPolicy.shouldPresent(
            hudRequested: isHUDVisible,
            runtimeLifecycle: runtimeLifecycle,
            windowValid: isWindowValid && !selectedWindow.isSynthetic,
            hideWhenUnfocused: hideHUDWhenGameUnfocused,
            gameFrontmost: isGameWindowFrontmost,
            layoutEditing: overlayLayoutEditEnabled,
            macGIFrontmost: frontmostApplicationPID == ProcessInfo.processInfo.processIdentifier)
        guard shouldPresent != isHUDPresented else { return }
        isHUDPresented = shouldPresent
        onHUDPresentationChanged?(shouldPresent)
    }

    private static let hideHUDWhenGameUnfocusedKey = "hud.hideWhenGameUnfocused"
    private static let backgroundTextInputPolicyKey = "input.backgroundTextPolicy"
    private static let hudMinimumLogLevelKey = "logging.hudMinimumLevel"
    private static let fileMinimumLogLevelKey = "logging.fileMinimumLevel"
    private static let inputBackendSelectionKey = "input.backend"

    var canChangeInputBackend: Bool {
        !inputDispatcherWasInjected && !selectedWindow.isHostedCloud && !changingCloudTarget
            && (runtimeLifecycle == .stopped || runtimeLifecycle == .failed)
    }

    func setInputBackendSelection(_ selection: InputBackendSelection) {
        guard canChangeInputBackend else {
            addLog(.warn, "Stop the BetterGI runtime before changing the input backend.")
            return
        }
        guard selection != inputBackendSelection else { return }

        inputDispatcher.shutdown()
        inputDispatcher = InputDispatcherFactory.make(
            selection: selection,
            launchArguments: launchArguments)
        inputBackendSelection = selection
        userDefaults.set(selection.rawValue, forKey: Self.inputBackendSelectionKey)
        addLog(.info, "Input backend changed to \(selection.deliveryMode.rawValue)")
    }

    func requestScreenCapturePermission() {
        let state = screenCapturePermissionCoordinator.requestOnce(
            source: "AppState.requestScreenCapturePermission")
        applyScreenCaptureAuthorizationState(state)
        switch state {
        case .granted:
            addLog(.info, "macOS Screen Recording permission is already granted.")
        case .restartRequired:
            addLog(.info, "macOS Screen Recording permission changed; reopen BetterGI before capture.")
        case .settingsRequired:
            addLog(.info, "Submitted the only Screen Recording permission request for this launch.")
        case .checking, .notRequested, .requesting:
            break
        }
    }

    func requestAccessibilityPermission() {
        let result = MacGIPermissionRequester.requestAccessibility()
        logPermissionRequestResult(result, name: "Accessibility")
        refreshPermissionStatus()
    }

    private func logPermissionRequestResult(
        _ result: MacGIPermissionRequester.RequestResult,
        name: String
    ) {
        switch result {
        case .alreadyGranted:
            addLog(.info, "macOS \(name) permission is already granted.")
        case .requestSubmitted:
            addLog(.info, "Submitted macOS \(name) permission request; reopen BetterGI after granting access if required.")
        }
    }

    private func applyScreenCaptureAuthorizationState(
        _ state: ScreenCaptureAuthorizationState
    ) {
        screenCaptureAuthorizationState = state
        screenCapturePermissionGranted = state.permitsCapture
        screenCapturePermissionRequestMessage = switch state {
        case .checking:
            "正在检查屏幕录制权限。"
        case .notRequested:
            nil
        case .requesting:
            "正在等待 macOS 屏幕录制授权。"
        case .settingsRequired:
            "本次启动已发出授权请求；完成授权后请退出并重新打开 BetterGI。"
        case .restartRequired:
            "屏幕录制权限已更改；请退出并重新打开 BetterGI 后再启动运行时。"
        case .granted:
            nil
        }
    }

    private func attemptAutoStartRuntime() {
        guard autoStartRuntimePending,
              runtimeLaunchReady,
              screenCapturePermissionGranted,
              accessibilityPermissionGranted,
              isWindowValid,
              !selectedWindow.isSynthetic,
              runtimeLifecycle == .stopped else { return }
        autoStartRuntimePending = false
        let source = if autoContinueSchedulerProgressName != nil {
            "--TaskProgress"
        } else if !autoStartSchedulerGroupNames.isEmpty {
            "--startGroups"
        } else {
            "--start-runtime"
        }
        addLog(.info, "\(source) accepted; starting BetterGI runtime when Core is ready.")
        startRuntime()
    }

    private func startScriptRepositoryAutoUpdateIfNeeded() {
        guard scriptRepositoryAutoUpdateTask == nil,
              let supervisor = betterGICoreSupervisor,
              let settings = commonSettings,
              settings.autoUpdateSubscribedScripts else { return }

        let hasCommandLineTask = autoContinueSchedulerProgressName != nil ||
            !autoStartSchedulerGroupNames.isEmpty
        waitForScriptRepositoryAutoUpdate =
            hasCommandLineTask && settings.autoUpdateBeforeCommandLineRun
        let commandLineRun = waitForScriptRepositoryAutoUpdate
        scriptRepositoryAutoUpdateTask = Task { [weak self] in
            guard let self else { return }
            do {
                let result = try await supervisor.autoUpdateSubscribedScripts(
                    commandLineRun: commandLineRun)
                await self.loadSchedulerGroupsFromCore()
                if result.attemptedCount == 0 {
                    self.addLog(.debug, "自动更新订阅脚本：没有需要更新的订阅。")
                } else {
                    self.addLog(
                        result.failureCount == 0 ? .info : .warn,
                        "自动更新订阅脚本完成：成功 \(result.successCount) 项，失败 \(result.failureCount) 项。")
                }
            } catch {
                self.addLog(.warn,
                    "自动更新订阅脚本失败，将继续使用本地脚本：\(error.localizedDescription)")
            }
        }
    }

    private func waitForCommandLineScriptRepositoryUpdateIfNeeded() async {
        guard waitForScriptRepositoryAutoUpdate,
              let task = scriptRepositoryAutoUpdateTask else { return }
        addLog(.info, "命令行任务正在等待订阅脚本更新完成。")
        await task.value
        waitForScriptRepositoryAutoUpdate = false
    }

    private func attemptAutoContinueSchedulerProgress() {
        guard let name = autoContinueSchedulerProgressName,
              coreStatus == .ok,
              runtimeLifecycle == .running,
              currentSchedulerProjectID == nil,
              oneDragonStatus.taskID == nil,
              isWindowValid,
              !selectedWindow.isSynthetic,
              !safetyGate.emergencyStop else { return }

        autoContinueSchedulerProgressName = nil
        addLog(.info, "--TaskProgress accepted; continuing scheduler progress \(name).")
        continueSchedulerProgress(name: name, displayName: name)
    }

    private func attemptAutoStartSchedulerGroups() {
        guard !autoStartSchedulerGroupNames.isEmpty,
              coreStatus == .ok,
              runtimeLifecycle == .running,
              !schedulerGroups.isEmpty,
              currentSchedulerProjectID == nil else { return }

        let requested = autoStartSchedulerGroupNames
        autoStartSchedulerGroupNames = []
        let knownNames = Set(schedulerGroups.map(\.name))
        let available = requested.filter(knownNames.contains)
        for name in requested where !knownNames.contains(name) {
            addLog(.warn, "--startGroups ignored unknown script group: \(name)")
        }
        guard !available.isEmpty else {
            addLog(.error, "--startGroups did not contain an available script group.")
            return
        }
        selectedSchedulerGroupName = available[0]
        startSchedulerGroups(names: available, continuous: true, loop: false)
    }

    private func attemptRelativeMouseDiagnostic() {
        guard relativeMouseDiagnosticPending else { return }
        relativeMouseDiagnosticPending = false
        Task { [weak self] in
            guard let self else { return }
            self.addLog(
                .info,
                "Relative mouse diagnostic is waiting for the selected game window "
                    + "to become frontmost.")
            var foregroundReady = false
            for _ in 0..<120 {
                guard !Task.isCancelled else { return }
                if self.isTargetWindowFrontmost(self.selectedWindow) {
                    foregroundReady = true
                    break
                }
                try? await Task.sleep(for: .milliseconds(500))
            }
            guard foregroundReady else {
                self.addLog(
                    .error,
                    "Relative mouse diagnostic timed out waiting for game focus.")
                return
            }
            let steps: [(String, InputAction)] = [
                ("left", .mouseMoveRelative(deltaX: -160, deltaY: 0)),
                ("right", .mouseMoveRelative(deltaX: 160, deltaY: 0)),
                ("up", .mouseMoveRelative(deltaX: 0, deltaY: -120)),
                ("down", .mouseMoveRelative(deltaX: 0, deltaY: 120)),
            ]
            self.addLog(
                .info,
                "Relative mouse diagnostic started: backend="
                    + "\(self.inputDispatcher.deliveryMode.rawValue), "
                    + "targetPID=\(self.selectedWindow.ownerPID).")
            for (name, action) in steps {
                let result = self.dispatchInput(action, source: .runtimeTrigger)
                guard result.allowed else {
                    self.addLog(
                        .error,
                        "Relative mouse diagnostic \(name) rejected: \(result.reason)")
                    _ = self.dispatchInput(.releaseAll, source: .runtimeTrigger)
                    return
                }
                try? await Task.sleep(for: .milliseconds(300))
            }
            for _ in 0..<12 {
                let result = self.dispatchInput(
                    .mouseMoveRelative(deltaX: 24, deltaY: 0),
                    source: .runtimeTrigger)
                guard result.allowed else {
                    self.addLog(
                        .error,
                        "Relative mouse diagnostic continuous move rejected: \(result.reason)")
                    _ = self.dispatchInput(.releaseAll, source: .runtimeTrigger)
                    return
                }
                try? await Task.sleep(for: .milliseconds(20))
            }
            _ = self.dispatchInput(.releaseAll, source: .runtimeTrigger)
            self.addLog(.info, "Relative mouse diagnostic completed.")
        }
    }

    func stopRuntime() {
        stopRuntime(
            completionMessage: "运行时已停止。",
            completionLog: "BetterGI runtime stopped.")
    }

    private func stopRuntime(
        completionMessage: String,
        completionLog: String
    ) {
        guard runtimeLifecycle == .running else { return }
        if keyMouseEventRecorder.isRecording {
            _ = try? keyMouseEventRecorder.stop()
            keyMouseRecordingState = "idle"
            addLog(.warn, "运行时停止，当前未保存的键鼠录制已丢弃。")
        }
        keyMouseRecordingStartTask?.cancel()
        keyMouseRecordingStartTask = nil
        stopAuxiliaryControlMonitor()
        releaseAllRuntimeInputs()
        runtimeLifecycle = .stopping
        runtimeLifecycleMessage = "正在停止 BetterGI 运行时..."
        Task { [weak self] in
            guard let self else { return }
            guard let supervisor = self.betterGICoreSupervisor else {
                self.runtimeLifecycle = .failed
                self.addLog(.error, "Cannot stop runtime: BetterGI Core is not ready.")
                return
            }
            do {
                self.addLog(.debug, "Requesting BetterGI Core runtime stop.")
                try await supervisor.stopRuntime()
                self.addLog(.debug, "BetterGI Core runtime stop acknowledged.")
                await self.frameProvider.stopCapture()
                self.cancelRuntimeGeometryRefresh()
                if self.selectedWindow.isHostedCloud, let host = self.cloudWebHost {
                    let released = await host.bridge.releaseAndSuspend()
                    if !released {
                        self.addLog(.warn, "Web SDK 未确认全部按键释放，将关闭窗口以终止网页连接。")
                        self.pendingCloudClose = true
                    }
                }
                self.captureTimestamps = []
                self.measuredCaptureFPS = 0
                self.captureStatus = .missing
                self.isHUDVisible = false
                self.runtimeTargetProcessID = nil
                self.runtimeLifecycle = .stopped
                self.runtimeLifecycleMessage = completionMessage
                self.appStatus = .idle
                self.addLog(.info, completionLog)
                if self.pendingCloudClose { self.finishCloudClose(); return }
                if let window = self.pendingRuntimeWindowSelection {
                    self.pendingRuntimeWindowSelection = nil
                    self.startAfterCloudSwitch = window.isHostedCloud != (self.inputDispatcher.deliveryMode == .webSdk)
                    self.applySelectedWindow(window)
                    self.addLog(.info,
                        "Restarting BetterGI runtime with the selected capture window.")
                    if !self.changingCloudTarget { self.startRuntime() }
                }
            } catch {
                self.pendingRuntimeWindowSelection = nil
                self.runtimeTargetProcessID = nil
                self.runtimeLifecycle = .failed
                self.runtimeLifecycleMessage = "停止失败：\(error.localizedDescription)"
                self.appStatus = .error
                self.addLog(.error, "Cannot stop runtime: \(error.localizedDescription)")
                self.cloudWebHost?.bridge.suspend()
                self.finishCloudClose()
            }
        }
    }

    func toggleRuntime() {
        if runtimeLifecycle == .running {
            stopRuntime()
        } else {
            startRuntime()
        }
    }

    private func loadSchedulerGroupsFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            setCoreCatalogUnavailable(BetterGICoreRPCError.socket("BetterGI Core is not running."))
            return
        }
        do {
            schedulerGroups = try await supervisor.listScriptGroups().sorted {
                if $0.index != $1.index { return $0.index < $1.index }
                return $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
            schedulerCatalogIssues = []
            if !schedulerGroups.contains(where: { $0.name == selectedSchedulerGroupName }) {
                selectedSchedulerGroupName = schedulerGroups.first?.name ?? ""
            }
            schedulerCatalogStatus = "Core loaded \(schedulerGroups.count)"
            addLog(.info, "Scheduler catalog loaded \(schedulerGroups.count) group(s) through BetterGI Core")
            attemptAutoContinueSchedulerProgress()
            attemptAutoStartSchedulerGroups()
        } catch {
            setCoreCatalogUnavailable(error)
            addLog(.error, "BetterGI Core catalog load failed: \(error.localizedDescription)")
        }
    }

    private func loadOneDragonConfigsFromCore(preferredName: String? = nil) async {
        guard let supervisor = betterGICoreSupervisor else {
            oneDragonConfigs = []
            selectedOneDragonConfigName = ""
            oneDragonDocument = nil
            oneDragonCatalogStatus = "Core unavailable"
            return
        }
        do {
            let configs = try await supervisor.listOneDragonConfigs()
                .sorted {
                    $0.name.localizedStandardCompare($1.name) == .orderedAscending
                }
            oneDragonConfigs = configs
            let selectedName =
                preferredName.flatMap { preferred in
                    configs.contains(where: { $0.name == preferred })
                        ? preferred
                        : nil
                }
                ?? configs.first(where: \.selected)?.name
                ?? configs.first(where: {
                    $0.name == selectedOneDragonConfigName
                })?.name
                ?? configs.first?.name
                ?? ""
            selectedOneDragonConfigName = selectedName
            oneDragonCatalogStatus = "Core loaded \(configs.count)"
            if selectedName.isEmpty {
                oneDragonDocument = nil
            } else {
                await loadOneDragonDocumentFromCore(name: selectedName)
            }
        } catch {
            oneDragonConfigs = []
            selectedOneDragonConfigName = ""
            oneDragonDocument = nil
            oneDragonCatalogStatus = "Core unavailable"
            addLog(.error, "加载一条龙配置失败：\(error.localizedDescription)")
        }
    }

    private func loadOneDragonDocumentFromCore(name: String) async {
        guard let supervisor = betterGICoreSupervisor else { return }
        do {
            let document = try await supervisor.oneDragonConfig(name: name)
            guard selectedOneDragonConfigName == name else { return }
            oneDragonDocument = document
        } catch {
            oneDragonDocument = nil
            addLog(.error, "读取一条龙配置失败：\(error.localizedDescription)")
        }
    }

    private func synchronizeOneDragonStatusFromCore() async {
        guard let supervisor = betterGICoreSupervisor else { return }
        do {
            let status = try await supervisor.oneDragonStatus()
            switch status.state {
            case "idle":
                oneDragonStatus = status
            case "running", "completed", "cancelled", "failed":
                guard let taskID = status.taskID else {
                    throw BetterGICoreRPCError.protocolViolation(
                        "oneDragon.status \(status.state) omitted taskId.")
                }
                oneDragonStatus = BetterGIOneDragonStatus(
                    taskID: taskID,
                    configName: status.configName,
                    state: oneDragonStatus.state,
                    error: status.error)
                try handleCoreOneDragonEvent(
                    taskID: taskID,
                    state: status.state,
                    error: status.error)
            case "stopping":
                oneDragonStatus = status
            default:
                throw BetterGICoreRPCError.protocolViolation(
                    "oneDragon.status contains unsupported state \(status.state).")
            }
        } catch {
            oneDragonStatus = BetterGIOneDragonStatus(
                taskID: nil,
                configName: nil,
                state: "unavailable",
                error: error.localizedDescription)
            addLog(.error, "同步一条龙状态失败：\(error.localizedDescription)")
        }
    }

    private func mutateOneDragonDocument(
        _ mutation: (inout BetterGIOneDragonConfigDocument) -> Void
    ) {
        guard oneDragonStatus.taskID == nil,
              var document = oneDragonDocument else {
            addLog(.error, "运行期间不能修改一条龙任务。")
            return
        }
        mutation(&document)
        oneDragonDocument = document
        saveOneDragonConfig()
    }

    private static func oneDragonObject(
        _ value: BetterGIJSONValue?
    ) -> [String: BetterGIJSONValue] {
        guard case .object(let object) = value else { return [:] }
        return object
    }

    private static func oneDragonStringArray(
        _ value: BetterGIJSONValue?
    ) -> [String] {
        switch value {
        case .strings(let values):
            return values
        case .array(let values):
            return values.compactMap {
                guard case .string(let value) = $0 else { return nil }
                return value
            }
        default:
            return []
        }
    }

    private static let terminalOneDragonStates = [
        "completed",
        "cancelled",
        "failed",
    ]

    private func loadScriptProjectsFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            scriptProjects = []
            return
        }
        do {
            scriptProjects = try await supervisor.listScriptProjects().sorted {
                $0.folderName.localizedStandardCompare($1.folderName) == .orderedAscending
            }
            addLog(.info, "Script catalog loaded \(scriptProjects.count) project(s) through BetterGI Core")
        } catch {
            scriptProjects = []
            addLog(.error, "BetterGI Core script catalog load failed: \(error.localizedDescription)")
        }
    }

    func loadScriptProjectCode(
        folderName: String
    ) async throws -> BetterGIScriptProjectCode {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.scriptProjectCode(folderName: folderName)
    }

    func captureArtifactSalvagePreview(
        javaScript: String
    ) async throws -> BetterGICoreArtifactSalvagePreview {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.artifactSalvagePreview(javaScript: javaScript)
    }

    func reloadPathingEntriesFromCore() {
        Task { [weak self] in
            await self?.loadPathingEntriesFromCore()
        }
    }

    private func loadPathingEntriesFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            pathingEntries = []
            pathingCatalogStatus = "Core unavailable"
            return
        }
        do {
            pathingEntries = try await supervisor.listPathingEntries()
            pathingCatalogStatus = "已加载 \(pathingEntries.filter { !$0.isDirectory }.count) 条路线"
            addLog(.info, "Pathing catalog loaded \(pathingEntries.count) entries through BetterGI Core")
        } catch {
            pathingEntries = []
            pathingCatalogStatus = "加载失败"
            addLog(.error, "BetterGI Core pathing catalog load failed: \(error.localizedDescription)")
        }
    }

    func loadPathingDetail(id: String) async throws -> BetterGIPathingDetail {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.pathingDetail(id: id)
    }

    func loadPathingSettings() async throws -> BetterGIPathingSettings {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.pathingSettings()
    }

    func savePathingSettings(
        _ settings: BetterGIPathingSettings
    ) async throws -> BetterGIPathingSettings {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        let saved = try await supervisor.savePathingSettings(settings)
        addLog(.info, "Core saved map pathing settings.")
        return saved
    }

    func openPathingRootLocation() {
        guard let supervisor = betterGICoreSupervisor else {
            addLog(.error, "Open pathing directory failed: BetterGI Core is unavailable.")
            return
        }
        Task { [weak self] in
            do {
                let path = try await supervisor.pathingRootLocation()
                guard NSWorkspace.shared.open(URL(fileURLWithPath: path)) else {
                    throw BetterGICoreRPCError.socket(
                        "Finder could not open the map pathing directory.")
                }
            } catch {
                self?.addLog(.error, "Open pathing directory failed: \(error.localizedDescription)")
            }
        }
    }

    func deletePathingEntry(id: String) {
        guard currentSchedulerProjectID == nil else {
            addLog(.error, "Cannot delete a pathing entry while a task is running.")
            return
        }
        guard let supervisor = betterGICoreSupervisor else {
            addLog(.error, "Delete pathing entry failed: BetterGI Core is unavailable.")
            return
        }
        Task { [weak self] in
            do {
                try await supervisor.deletePathingEntry(id: id)
                await self?.loadPathingEntriesFromCore()
                self?.addLog(.info, "Core deleted pathing entry \(id).")
            } catch {
                self?.addLog(.error, "Delete pathing entry failed: \(error.localizedDescription)")
            }
        }
    }

    func runPathingEntry(id: String) {
        guard currentSchedulerProjectID == nil else {
            addLog(.error, "Cannot run pathing: another task is already active.")
            return
        }
        guard let supervisor = betterGICoreSupervisor, coreStatus == .ok else {
            addLog(.error, "Cannot run pathing: BetterGI Core is not ready.")
            return
        }
        guard runtimeLifecycle == .running else {
            addLog(.error, "Cannot run pathing: start the BetterGI runtime first.")
            return
        }
        guard isWindowValid, !selectedWindow.isSynthetic else {
            addLog(.error, "Cannot run pathing: no real on-screen game window is selected.")
            return
        }
        schedulerExecutionTask?.cancel()
        schedulerExecutionStatus = "Starting"
        schedulerExecutionError = nil
        schedulerExecutionTask = Task { [weak self] in
            do {
                let taskID = try await supervisor.runPathingEntry(id: id)
                guard !Task.isCancelled, let self else { return }
                self.handleCoreSchedulerRunAccepted(
                    taskID: taskID,
                    groupName: "地图追踪:\(id)")
            } catch {
                self?.schedulerExecutionStatus = "Failed"
                self?.schedulerExecutionError = error.localizedDescription
                self?.currentSchedulerProjectID = nil
                self?.appStatus = .error
                self?.addLog(.error, "Core pathing start failed: \(error.localizedDescription)")
            }
        }
    }

    private func setCoreCatalogUnavailable(_ error: Error) {
        schedulerGroups = []
        oneDragonConfigs = []
        selectedOneDragonConfigName = ""
        oneDragonDocument = nil
        oneDragonStatus = BetterGIOneDragonStatus(
            taskID: nil,
            configName: nil,
            state: "idle",
            error: nil)
        oneDragonCatalogStatus = "Core unavailable"
        scriptProjects = []
        pathingEntries = []
        pathingCatalogStatus = "Core unavailable"
        selectedSchedulerGroupName = ""
        schedulerCatalogStatus = "Core unavailable"
        schedulerCatalogIssues = [
            CoreCatalogIssue(path: "Core/catalog", message: error.localizedDescription)
        ]
        hotKeyBindings = []
        keyBindingSettings = nil
        keyBindings = .bgiDefault
        hotKeyMonitor.stop()
    }

    var enabledFeatures: [MacGIFeature] {
        features.filter(\.isEnabled)
    }

    var runtimeMetrics: [RuntimeMetric] {
        [
            RuntimeMetric(title: "Game Window", value: gameWindowStatus.label, status: gameWindowStatus),
            RuntimeMetric(title: "Capture", value: "\(captureFPS) FPS", status: captureStatus),
            RuntimeMetric(title: "Input", value: inputStatus.label, status: inputStatus),
            RuntimeMetric(title: "Core", value: coreStatus.label, status: coreStatus),
            RuntimeMetric(title: "HUD", value: isHUDPresented ? "Visible" : "Hidden", status: isHUDPresented ? .ok : .missing)
        ]
    }

    var overlayStatusItems: [OverlayStatusItem] {
        let definitions = [
            ("AutoPick", "拾取", "\u{f256}"),
            ("AutoSkip", "剧情", "\u{f075}"),
            ("AutoHangout", "邀约", "\u{e5c8}"),
            ("AutoFish", "钓鱼", "\u{f578}"),
            ("QuickTeleport", "传送", "\u{f3c5}")
        ]
        return definitions.map { id, name, glyph in
            let enabled = id == "AutoHangout"
                ? (autoSkipTriggerSettings?.autoHangoutEventEnabled ?? false)
                : (features.first(where: { $0.id == id })?.isEnabled ?? false)
            return OverlayStatusItem(id: id, glyph: glyph, name: name, isEnabled: enabled)
        }
    }

    var overlayMetricDisplayItems: [OverlayDisplayMetric] {
        var items = [
            OverlayDisplayMetric(id: "capture-fps", name: "截图帧率", value: "\(captureFPS)")
        ]
        if let value = systemMetrics.gpuPercent {
            items.append(OverlayDisplayMetric(
                id: "gpu-usage", name: "GPU占用", value: Self.formatPercent(value)))
        }
        if let value = systemMetrics.systemCPUPercent {
            items.append(OverlayDisplayMetric(
                id: "cpu-usage", name: "CPU占用", value: Self.formatPercent(value)))
        }
        if let value = systemMetrics.systemMemoryPercent {
            items.append(OverlayDisplayMetric(
                id: "memory-usage", name: "内存占用", value: Self.formatPercent(value)))
        }
        if let bytes = systemMetrics.bgiPhysicalFootprintBytes {
            items.append(OverlayDisplayMetric(
                id: "bgi-memory", name: "BGI内存", value: Self.formatMemory(bytes)))
        }
        if let value = systemMetrics.bgiCPUPercent {
            items.append(OverlayDisplayMetric(
                id: "bgi-cpu", name: "BGI CPU", value: String(format: "%.1f%%", value)))
        }
        return items
    }

    private static func formatPercent(_ value: Double) -> String {
        String(format: "%.0f%%", value)
    }

    private static func formatMemory(_ bytes: UInt64) -> String {
        let mebibytes = Double(bytes) / 1_048_576
        if mebibytes >= 1_024 {
            return String(format: "%.1fGB", mebibytes / 1_024)
        }
        return String(format: "%.0fMB", mebibytes)
    }

    var filteredLogs: [LogEntry] {
        recentLogs
            .filter { $0.level >= logLevelFilter }
            .filter { entry in
                logSearchText.isEmpty || entry.message.localizedCaseInsensitiveContains(logSearchText)
            }
    }

    var hudLogs: [LogEntry] {
        Array(
            recentLogs
                .lazy
                .filter { $0.level >= self.hudMinimumLogLevel }
                .prefix(hudMaxLogLines)
        )
    }

    var stateDump: String {
        """
        {
          "appStatus": "\(appStatus.label)",
          "gameWindowStatus": "\(gameWindowStatus.label)",
          "captureStatus": "\(captureStatus.label)",
          "inputStatus": "\(inputStatus.label)",
          "coreStatus": "\(coreStatus.label)",
          "hudRequested": \(isHUDVisible),
          "hudPresented": \(isHUDPresented),
          "gameWindowFrontmost": \(isGameWindowFrontmost),
          "overlay": {
            "logBox": \(showOverlayLogBox),
            "status": \(showOverlayStatus),
            "metrics": \(showOverlayMetrics),
            "directions": \(showOverlayDirections),
            "uidCover": \(overlayUidCoverEnabled)
          },
          "enabledFeatures": [\(enabledFeatures.map { "\"\($0.id)\"" }.joined(separator: ", "))],
          "keyBindings": {
            "globalKeyMappingEnabled": \(keyBindings.globalKeyMappingEnabled),
            "bindings": \(keyBindings.bindings.count),
            "pickUpOrInteract": "\(keyBindings.key(for: .pickUpOrInteract).displayName)"
          },
          "coreScheduler": {
            "taskId": "\(currentSchedulerProjectID ?? "")",
            "status": "\(schedulerExecutionStatus)",
            "selectedGroup": "\(selectedSchedulerGroupName)"
          },
          "debugConfidence": \(String(format: "%.2f", debugConfidence)),
          "selectedWindow": "\(selectedWindow.displayName)",
          "windowValid": \(isWindowValid)
        }
        """
    }

    func pause() {
        guard let supervisor = betterGICoreSupervisor, let taskID = currentSchedulerProjectID else {
            appStatus = .error
            addLog(.error, "Cannot pause: no BetterGI Core scheduler task is active.")
            return
        }
        Task { [weak self] in
            do {
                try await supervisor.pauseScheduler(taskID: taskID)
                self?.handleCoreSchedulerControlAccepted(taskID: taskID, state: "paused")
            } catch {
                self?.handleCoreSchedulerControlFailed(taskID: taskID, operation: "pause", error: error)
            }
        }
    }

    func toggleHUD() {
        isHUDVisible.toggle()
        addLog(.info, "HUD display \(isHUDVisible ? "enabled" : "disabled")")
    }

    func addTestLog() {
        addLog(.info, "Core=\(coreStatus.label), scheduler=\(schedulerExecutionStatus), group=\(selectedSchedulerGroupName)")
    }

    func addLog(_ level: LogLevel, _ message: String) {
        let entry = LogEntry(timestamp: Date(), level: level, message: message)
        recentLogs.insert(entry, at: 0)
        if recentLogs.count > 160 {
            recentLogs.removeLast(recentLogs.count - 160)
        }
        if entry.level >= fileMinimumLogLevel {
            runtimeLogWriter.append(entry)
        }
    }

    func flushRuntimeLogs() {
        runtimeLogWriter.flush()
    }

    func clearLogs() {
        recentLogs.removeAll()
        addLog(.info, "Logs cleared")
    }

    func exportLogs() {
        do {
            try runtimeResourceStore.createDirectorySkeleton()
            let destination = try UILogFileExporter.export(
                entries: recentLogs.reversed(),
                to: runtimeResourceStore.logURL
            )
            addLog(.info, "Logs exported: \(destination.path)")
        } catch {
            addLog(.error, "Log export failed: \(error.localizedDescription)")
        }
    }

    func reloadOneDragonConfigsFromCore() {
        Task { [weak self] in
            await self?.loadOneDragonConfigsFromCore()
        }
    }

    func selectOneDragonConfig(_ name: String) {
        guard selectedOneDragonConfigName != name ||
                oneDragonDocument?.name != name else { return }
        guard let supervisor = betterGICoreSupervisor else {
            addLog(.error, "无法选择一条龙配置：Core 尚未就绪。")
            return
        }
        selectedOneDragonConfigName = name
        Task { [weak self] in
            do {
                try await supervisor.selectOneDragonConfig(name: name)
                await self?.loadOneDragonConfigsFromCore(preferredName: name)
            } catch {
                self?.addLog(.error, "选择一条龙配置失败：\(error.localizedDescription)")
                await self?.loadOneDragonConfigsFromCore()
            }
        }
    }

    func createOneDragonConfig(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let supervisor = betterGICoreSupervisor else {
            addLog(.error, "无法新建一条龙配置：名称为空或 Core 尚未就绪。")
            return
        }
        Task { [weak self] in
            do {
                let document = try await supervisor.createOneDragonConfig(name: trimmed)
                self?.selectedOneDragonConfigName = document.name
                self?.oneDragonDocument = document
                await self?.loadOneDragonConfigsFromCore(preferredName: document.name)
            } catch {
                self?.addLog(.error, "新建一条龙配置失败：\(error.localizedDescription)")
            }
        }
    }

    func renameSelectedOneDragonConfig(to newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let supervisor = betterGICoreSupervisor,
              !selectedOneDragonConfigName.isEmpty else {
            addLog(.error, "无法重命名一条龙配置。")
            return
        }
        let oldName = selectedOneDragonConfigName
        Task { [weak self] in
            do {
                let document = try await supervisor.renameOneDragonConfig(
                    name: oldName,
                    newName: trimmed)
                self?.selectedOneDragonConfigName = document.name
                self?.oneDragonDocument = document
                await self?.loadOneDragonConfigsFromCore(preferredName: document.name)
            } catch {
                self?.addLog(.error, "重命名一条龙配置失败：\(error.localizedDescription)")
            }
        }
    }

    func deleteSelectedOneDragonConfig() {
        guard oneDragonStatus.taskID == nil,
              let supervisor = betterGICoreSupervisor,
              !selectedOneDragonConfigName.isEmpty else {
            addLog(.error, "运行期间不能删除一条龙配置。")
            return
        }
        let name = selectedOneDragonConfigName
        Task { [weak self] in
            do {
                let selected = try await supervisor.deleteOneDragonConfig(name: name)
                await self?.loadOneDragonConfigsFromCore(preferredName: selected)
            } catch {
                self?.addLog(.error, "删除一条龙配置失败：\(error.localizedDescription)")
            }
        }
    }

    func setOneDragonConfigValue(_ key: String, _ value: BetterGIJSONValue) {
        guard var document = oneDragonDocument else { return }
        document.config[key] = value
        oneDragonDocument = document
    }

    func oneDragonStringValue(_ key: String, default defaultValue: String = "") -> String {
        guard case .string(let value) = oneDragonDocument?.config[key] else {
            return defaultValue
        }
        return value
    }

    func oneDragonBoolValue(_ key: String, default defaultValue: Bool = false) -> Bool {
        guard case .bool(let value) = oneDragonDocument?.config[key] else {
            return defaultValue
        }
        return value
    }

    func oneDragonIntValue(_ key: String, default defaultValue: Int = 0) -> Int {
        switch oneDragonDocument?.config[key] {
        case .integer(let value):
            return Int(value)
        case .number(let value):
            return Int(value)
        default:
            return defaultValue
        }
    }

    func oneDragonStringsValue(_ key: String) -> [String] {
        switch oneDragonDocument?.config[key] {
        case .strings(let values):
            return values
        case .array(let values):
            return values.compactMap {
                guard case .string(let value) = $0 else { return nil }
                return value
            }
        default:
            return []
        }
    }

    func resetOneDragonBossCount() {
        guard let document = oneDragonDocument, let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            do {
                self?.oneDragonDocument = try await supervisor.resetOneDragonBossCount(name: document.name)
            } catch {
                self?.addLog(.error, "重置累计领奖次数失败：\(error.localizedDescription)")
            }
        }
    }

    func saveOneDragonConfig() {
        guard let supervisor = betterGICoreSupervisor,
              let document = oneDragonDocument,
              oneDragonStatus.taskID == nil else {
            addLog(.error, "运行期间不能保存一条龙配置。")
            return
        }
        Task { [weak self] in
            do {
                let saved = try await supervisor.saveOneDragonConfig(document)
                self?.oneDragonDocument = saved
                await self?.loadOneDragonConfigsFromCore(preferredName: saved.name)
                self?.addLog(.info, "一条龙配置已保存：\(saved.name)")
            } catch {
                self?.addLog(.error, "保存一条龙配置失败：\(error.localizedDescription)")
            }
        }
    }

    func setOneDragonTaskEnabled(id: String, enabled: Bool) {
        mutateOneDragonDocument { document in
            guard let index = document.tasks.firstIndex(where: { $0.id == id }) else {
                return
            }
            document.tasks[index].isEnabled = enabled
            var values = Self.oneDragonObject(
                document.config["TaskEnabledList"])
            values[id] = .bool(enabled)
            document.config["TaskEnabledList"] = .object(values)
        }
    }

    func addOneDragonTask(_ name: String) {
        guard !name.isEmpty else { return }
        mutateOneDragonDocument { document in
            let id = UUID().uuidString
            var definitions = Self.oneDragonObject(
                document.config["TaskDefinitions"])
            var enabled = Self.oneDragonObject(
                document.config["TaskEnabledList"])
            var order = Self.oneDragonStringArray(
                document.config["TaskOrder"])
            let insertionIndex: Int
            if document.builtInTaskNames.contains(name) {
                insertionIndex = document.tasks.lastIndex {
                    document.builtInTaskNames.contains($0.name)
                }.map { $0 + 1 } ?? 0
            } else {
                insertionIndex = document.tasks.endIndex
            }
            definitions[id] = .string(name)
            enabled[id] = .bool(true)
            order.insert(id, at: min(insertionIndex, order.endIndex))
            document.config["TaskDefinitions"] = .object(definitions)
            document.config["TaskEnabledList"] = .object(enabled)
            document.config["TaskOrder"] = .strings(order)
            document.tasks.insert(
                BetterGIOneDragonTask(
                    id: id,
                    name: name,
                    isEnabled: true,
                    isResumeStep: false),
                at: insertionIndex)
        }
    }

    func removeOneDragonTask(id: String) {
        mutateOneDragonDocument { document in
            document.tasks.removeAll { $0.id == id }
            var definitions = Self.oneDragonObject(
                document.config["TaskDefinitions"])
            var enabled = Self.oneDragonObject(
                document.config["TaskEnabledList"])
            definitions[id] = nil
            enabled[id] = nil
            document.config["TaskDefinitions"] = .object(definitions)
            document.config["TaskEnabledList"] = .object(enabled)
            document.config["TaskOrder"] = .strings(
                Self.oneDragonStringArray(document.config["TaskOrder"])
                    .filter { $0 != id })
            if case .string(let nextTaskID) = document.config["NextTaskId"],
               nextTaskID == id {
                document.config["NextTaskId"] = .string("")
            }
        }
    }

    func moveOneDragonTask(id: String, offset: Int) {
        mutateOneDragonDocument { document in
            guard let source = document.tasks.firstIndex(where: { $0.id == id }) else {
                return
            }
            let destination = source + offset
            guard document.tasks.indices.contains(destination) else { return }
            document.tasks.swapAt(source, destination)
            document.config["TaskOrder"] = .strings(document.tasks.map(\.id))
        }
    }

    func setOneDragonResumeTask(id: String?) {
        mutateOneDragonDocument { document in
            let nextID = id ?? ""
            document.config["NextTaskId"] = .string(nextID)
            for index in document.tasks.indices {
                document.tasks[index].isResumeStep =
                    document.tasks[index].id == nextID
            }
        }
    }

    func runOneDragon() {
        guard canRunOneDragon,
              let supervisor = betterGICoreSupervisor,
              !selectedOneDragonConfigName.isEmpty else {
            addLog(.error, "无法启动一条龙：\(oneDragonRunReadiness)")
            return
        }
        let configName = selectedOneDragonConfigName
        oneDragonExecutionTask?.cancel()
        oneDragonStatus = BetterGIOneDragonStatus(
            taskID: nil,
            configName: configName,
            state: "starting",
            error: nil)
        oneDragonExecutionTask = Task { [weak self] in
            do {
                let status = try await supervisor.startOneDragon(name: configName)
                guard !Task.isCancelled, let self else { return }
                if !Self.terminalOneDragonStates.contains(self.oneDragonStatus.state) {
                    self.oneDragonStatus = status
                    self.appStatus = .running
                }
            } catch {
                self?.oneDragonStatus = BetterGIOneDragonStatus(
                    taskID: nil,
                    configName: configName,
                    state: "failed",
                    error: error.localizedDescription)
                self?.appStatus = .error
                self?.addLog(.error, "启动一条龙失败：\(error.localizedDescription)")
            }
        }
    }

    func stopOneDragon() {
        oneDragonExecutionTask?.cancel()
        oneDragonExecutionTask = nil
        guard let supervisor = betterGICoreSupervisor,
              let taskID = oneDragonStatus.taskID else { return }
        Task { [weak self] in
            do {
                self?.oneDragonStatus = try await supervisor.stopOneDragon(
                    taskID: taskID)
            } catch {
                self?.addLog(.error, "停止一条龙失败：\(error.localizedDescription)")
            }
        }
    }

    func handleCoreOneDragonEvent(
        taskID: String,
        state: String,
        error: String?
    ) throws {
        guard state == "running" || Self.terminalOneDragonStates.contains(state) else {
            throw BetterGICorePlatformAdapterError.invalidParameters(
                "oneDragon.event contains unsupported state \(state).")
        }
        if let activeTaskID = oneDragonStatus.taskID,
           activeTaskID != taskID {
            throw BetterGICorePlatformAdapterError.invalidParameters(
                "oneDragon.event taskId \(taskID) does not match active task \(activeTaskID).")
        }
        if Self.terminalOneDragonStates.contains(state),
           oneDragonStatus.taskID == nil {
            throw BetterGICorePlatformAdapterError.invalidParameters(
                "oneDragon.event terminal state \(state) has no active task.")
        }
        let configName = oneDragonStatus.configName ?? selectedOneDragonConfigName
        oneDragonStatus = BetterGIOneDragonStatus(
            taskID: Self.terminalOneDragonStates.contains(state) ? nil : taskID,
            configName: configName,
            state: state,
            error: error)
        switch state {
        case "running":
            appStatus = .running
        case "completed", "cancelled":
            oneDragonExecutionTask = nil
            appStatus = .idle
        case "failed":
            oneDragonExecutionTask = nil
            appStatus = .error
        default:
            preconditionFailure("OneDragon event state was validated before mutation.")
        }
    }

    var selectedOneDragonConfig: BetterGIOneDragonConfigSummary? {
        oneDragonConfigs.first { $0.name == selectedOneDragonConfigName }
    }

    var canRunOneDragon: Bool {
        coreStatus == .ok
            && runtimeLifecycle == .running
            && selectedOneDragonConfig?.enabledTaskCount ?? 0 > 0
            && isWindowValid
            && !selectedWindow.isSynthetic
            && currentSchedulerProjectID == nil
            && oneDragonStatus.taskID == nil
            && !safetyGate.emergencyStop
    }

    var oneDragonRunReadiness: String {
        guard coreStatus == .ok else { return "Core 尚未就绪" }
        guard runtimeLifecycle == .running else { return "请先启动 BetterGI 运行时" }
        guard selectedOneDragonConfig != nil else { return "尚未选择配置" }
        guard selectedOneDragonConfig?.enabledTaskCount ?? 0 > 0 else {
            return "请至少启用一个任务"
        }
        guard isWindowValid, !selectedWindow.isSynthetic else {
            return "尚未选择真实游戏窗口"
        }
        guard currentSchedulerProjectID == nil else { return "调度器正在运行" }
        guard oneDragonStatus.taskID == nil else { return "一条龙正在运行" }
        guard !safetyGate.emergencyStop else { return "紧急停止已启用" }
        if dryRunLaunchEnabled { return "Dry-Run：不会发送真实输入" }
        return "已就绪"
    }

    func runSchedulerGroups() {
        guard selectedSchedulerGroup != nil else {
            schedulerExecutionStatus = "Group unavailable"
            addLog(.error, "Cannot run scheduler: no script group is selected.")
            return
        }
        runSchedulerGroups(
            names: [selectedSchedulerGroupName],
            continuous: false,
            loop: false
        )
    }

    func runContinuousSchedulerGroups(names: [String], loop: Bool) {
        runSchedulerGroups(names: names, continuous: true, loop: loop)
    }

    func loadSchedulerProgress() async throws -> [BetterGISchedulerProgressSummary] {
        guard let supervisor = betterGICoreSupervisor else {
            throw BetterGICoreRPCError.socket("BetterGI Core is unavailable.")
        }
        return try await supervisor.schedulerProgress()
    }

    func continueSchedulerProgress(name: String, displayName: String) {
        guard currentSchedulerProjectID == nil, oneDragonStatus.taskID == nil else {
            addLog(.error, "Cannot continue scheduler progress: another task is active.")
            return
        }
        guard let supervisor = betterGICoreSupervisor, coreStatus == .ok else {
            schedulerExecutionStatus = "Core unavailable"
            addLog(.error, "Cannot continue scheduler progress: BetterGI Core is not ready.")
            return
        }
        guard runtimeLifecycle == .running else {
            schedulerExecutionStatus = "Runtime stopped"
            addLog(.error, "Cannot continue scheduler progress: start the runtime first.")
            return
        }
        guard isWindowValid, !selectedWindow.isSynthetic else {
            schedulerExecutionStatus = "Window unavailable"
            addLog(.error, "Cannot continue scheduler progress: no real game window is selected.")
            return
        }
        guard !safetyGate.emergencyStop else {
            schedulerExecutionStatus = "Emergency stop"
            addLog(.error, "Cannot continue scheduler progress: emergency stop is enabled.")
            return
        }

        schedulerExecutionTask?.cancel()
        schedulerExecutionStatus = "Starting"
        schedulerExecutionError = nil
        schedulerExecutionTask = Task { [weak self] in
            do {
                let taskID = try await supervisor.continueSchedulerProgress(name: name)
                guard !Task.isCancelled, let self else { return }
                self.handleCoreSchedulerRunAccepted(
                    taskID: taskID,
                    groupName: displayName
                )
            } catch {
                self?.schedulerExecutionStatus = "Failed"
                self?.schedulerExecutionError = error.localizedDescription
                self?.currentSchedulerProjectID = nil
                self?.appStatus = .error
                self?.addLog(
                    .error,
                    "Core scheduler continue failed: \(error.localizedDescription)"
                )
            }
        }
    }

    private func runSchedulerGroups(
        names: [String],
        continuous: Bool,
        loop: Bool
    ) {
        guard currentSchedulerProjectID == nil, oneDragonStatus.taskID == nil else {
            addLog(.error, "Cannot run scheduler: another scheduler task is already active.")
            return
        }
        guard betterGICoreSupervisor != nil, coreStatus == .ok else {
            schedulerExecutionStatus = "Core unavailable"
            addLog(.error, "Cannot run scheduler: BetterGI Core is not ready.")
            return
        }
        guard runtimeLifecycle == .running else {
            schedulerExecutionStatus = "Runtime stopped"
            addLog(.error, "Cannot run scheduler: start the BetterGI runtime first.")
            return
        }
        guard !names.isEmpty else {
            schedulerExecutionStatus = "Group unavailable"
            addLog(.error, "Cannot run scheduler: no script groups were selected.")
            return
        }
        let availableNames = Set(schedulerGroups.map(\.name))
        guard names.allSatisfy(availableNames.contains) else {
            schedulerExecutionStatus = "Group unavailable"
            addLog(.error, "Cannot run scheduler: a selected script group is unavailable.")
            return
        }
        guard isWindowValid, !selectedWindow.isSynthetic else {
            schedulerExecutionStatus = "Window unavailable"
            addLog(.error, "Cannot run scheduler: no real on-screen game window is selected.")
            return
        }
        guard !safetyGate.emergencyStop else {
            schedulerExecutionStatus = "Emergency stop"
            addLog(.error, "Cannot run scheduler: emergency stop is enabled.")
            return
        }
        startSchedulerGroups(names: names, continuous: continuous, loop: loop)
    }

    private func startSchedulerGroups(names: [String], continuous: Bool, loop: Bool) {
        guard let supervisor = betterGICoreSupervisor, !names.isEmpty else { return }
        schedulerExecutionTask?.cancel()
        let displayName = names.joined(separator: ",")
        schedulerExecutionStatus = "Starting"
        schedulerExecutionError = nil
        schedulerExecutionTask = Task { [weak self] in
            do {
                let taskID = continuous
                    ? try await supervisor.runSchedulerGroups(names: names, loop: loop)
                    : try await supervisor.runSchedulerGroup(name: names[0])
                guard !Task.isCancelled else { return }
                guard let self else { return }
                self.handleCoreSchedulerRunAccepted(taskID: taskID, groupName: displayName)
            } catch {
                self?.schedulerExecutionStatus = "Failed"
                self?.schedulerExecutionError = error.localizedDescription
                self?.currentSchedulerProjectID = nil
                self?.appStatus = .error
                self?.addLog(.error, "Core scheduler start failed: \(error.localizedDescription)")
            }
        }
    }

    nonisolated static func startGroupNames(from arguments: [String]) -> [String] {
        guard arguments.count > 1,
              arguments[1].trimmingCharacters(in: .whitespacesAndNewlines)
                .caseInsensitiveCompare("--startGroups") == .orderedSame
        else { return [] }
        return arguments.dropFirst(2)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    nonisolated static func taskProgressName(from arguments: [String]) -> String? {
        guard arguments.count >= 3,
              arguments[1].trimmingCharacters(in: .whitespacesAndNewlines)
                .caseInsensitiveCompare("--TaskProgress") == .orderedSame,
              arguments.dropFirst(3).allSatisfy({
                  $0 == "--dry-run" || $0 == "--disable-hud-focus-hiding"
              })
        else { return nil }
        let name = arguments[2].trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : name
    }

    func handleCoreSchedulerRunAccepted(taskID: String, groupName: String) {
        guard !Self.terminalSchedulerStates.contains(schedulerExecutionStatus) else { return }
        currentSchedulerProjectID = taskID
        appStatus = .running
        schedulerExecutionStatus = "running"
        addLog(.info, "Core scheduler started group \(groupName) as \(taskID)")
    }

    private func synchronizeSchedulerStatusFromCore() async {
        guard let supervisor = betterGICoreSupervisor else { return }
        do {
            let status = try await supervisor.schedulerStatus()
            switch status.state {
            case "idle":
                currentSchedulerProjectID = nil
                schedulerExecutionStatus = "Idle"
                schedulerExecutionError = nil
            case "stopping":
                guard let taskID = status.taskID else {
                    throw BetterGICoreRPCError.protocolViolation(
                        "scheduler.status stopping state omitted taskId.")
                }
                currentSchedulerProjectID = taskID
                schedulerExecutionStatus = status.state
                schedulerExecutionError = status.error
            case "running", "paused", "completed", "cancelled", "failed":
                guard let taskID = status.taskID else {
                    throw BetterGICoreRPCError.protocolViolation(
                        "scheduler.status \(status.state) state omitted taskId.")
                }
                try handleCoreSchedulerEvent(
                    taskID: taskID, state: status.state, error: status.error)
            default:
                throw BetterGICoreRPCError.protocolViolation(
                    "scheduler.status contains unsupported state \(status.state).")
            }
        } catch {
            schedulerExecutionStatus = "Status unavailable"
            schedulerExecutionError = error.localizedDescription
            addLog(.error, "Core scheduler status sync failed: \(error.localizedDescription)")
        }
    }

    func handleCoreSchedulerControlAccepted(taskID: String, state: String) {
        guard !Self.terminalSchedulerStates.contains(schedulerExecutionStatus) else { return }
        guard currentSchedulerProjectID == taskID else { return }
        switch state {
        case "running":
            schedulerExecutionStatus = state
            appStatus = .running
            addLog(.info, "Core scheduler resumed \(taskID)")
        case "paused":
            schedulerExecutionStatus = state
            appStatus = .paused
            addLog(.warn, "Core scheduler paused \(taskID)")
        case "stopping":
            schedulerExecutionStatus = state
            addLog(.warn, "Core scheduler stop requested for \(taskID)")
        default:
            addLog(.error, "Unsupported scheduler control response: \(state)")
        }
    }

    func handleCoreSchedulerControlFailed(taskID: String, operation: String, error: Error) {
        guard currentSchedulerProjectID == taskID else { return }
        guard !Self.terminalSchedulerStates.contains(schedulerExecutionStatus) else { return }
        schedulerExecutionStatus = "\(operation.capitalized) failed"
        schedulerExecutionError = error.localizedDescription
        appStatus = .error
        addLog(.error, "Core scheduler \(operation) failed: \(error.localizedDescription)")
    }

    func handleCoreSchedulerEvent(taskID: String, state: String, error: String?) throws {
        if let currentSchedulerProjectID, currentSchedulerProjectID != taskID {
            throw BetterGICorePlatformAdapterError.invalidParameters(
                "scheduler.event taskId \(taskID) does not match active task \(currentSchedulerProjectID)."
            )
        }

        schedulerExecutionStatus = state
        switch state {
        case "running":
            currentSchedulerProjectID = taskID
            schedulerExecutionError = nil
            appStatus = .running
        case "paused":
            currentSchedulerProjectID = taskID
            appStatus = .paused
        case "completed", "cancelled":
            currentSchedulerProjectID = nil
            schedulerExecutionError = nil
            schedulerExecutionTask = nil
            appStatus = .idle
        case "failed":
            currentSchedulerProjectID = nil
            schedulerExecutionError = error ?? "Core scheduler failed without error details."
            schedulerExecutionTask = nil
            appStatus = .error
        default:
            throw BetterGICorePlatformAdapterError.invalidParameters(
                "scheduler.event contains unsupported state \(state)."
            )
        }
    }

    private static let terminalSchedulerStates = ["completed", "cancelled", "failed"]

    var selectedSchedulerGroup: BetterGIScriptGroupSummary? {
        schedulerGroups.first { $0.name == selectedSchedulerGroupName }
    }

    var canRunScheduler: Bool {
        coreStatus == .ok
            && runtimeLifecycle == .running
            && selectedSchedulerGroup != nil
            && isWindowValid
            && !selectedWindow.isSynthetic
            && currentSchedulerProjectID == nil
            && oneDragonStatus.taskID == nil
            && !safetyGate.emergencyStop
    }

    var schedulerRunReadiness: String {
        guard coreStatus == .ok else { return "Core 尚未就绪" }
        guard runtimeLifecycle == .running else { return "请先启动 BetterGI 运行时" }
        guard selectedSchedulerGroup != nil else { return "尚未选择配置组" }
        guard isWindowValid, !selectedWindow.isSynthetic else { return "尚未选择真实游戏窗口" }
        guard currentSchedulerProjectID == nil else { return "调度器正在运行" }
        guard oneDragonStatus.taskID == nil else { return "一条龙正在运行" }
        guard !safetyGate.emergencyStop else { return "紧急停止已启用" }
        if dryRunLaunchEnabled { return "Dry-Run：不会发送真实输入" }
        return "已就绪"
    }

    func cancelSchedulerGroups() {
        schedulerExecutionTask?.cancel()
        schedulerExecutionTask = nil
        let taskID = currentSchedulerProjectID
        guard let supervisor = betterGICoreSupervisor, let taskID else {
            schedulerExecutionStatus = "Cancelled"
            schedulerExecutionError = nil
            appStatus = .idle
            return
        }
        Task { [weak self] in
            do {
                try await supervisor.stopScheduler(taskID: taskID)
                self?.handleCoreSchedulerControlAccepted(taskID: taskID, state: "stopping")
            } catch {
                self?.handleCoreSchedulerControlFailed(taskID: taskID, operation: "stop", error: error)
            }
        }
    }

    func featureEnabled(_ id: String) -> Bool {
        features.first(where: { $0.id == id })?.isEnabled ?? false
    }

    func canControlFeature(_ id: String) -> Bool {
        betterGICoreSupervisor != nil
            && features.contains(where: { $0.id == id && $0.canSetEnabled })
    }

    func setFeature(_ id: String, enabled: Bool) {
        guard let featureName = features.first(where: { $0.id == id })?.name,
              let supervisor = betterGICoreSupervisor else {
            addLog(.error, "Feature \(id) is not exposed by BetterGI Core.")
            return
        }
        Task { [weak self] in
            do {
                try await supervisor.setTriggerEnabled(name: id, enabled: enabled)
                await self?.loadTriggerStatesFromCore()
                self?.addLog(.info, "Core \(featureName) \(enabled ? "enabled" : "disabled")")
            } catch {
                self?.addLog(.error, "Core failed to update \(featureName): \(error.localizedDescription)")
            }
        }
    }

    private static let triggerPresentation: [String: (detail: String, icon: BGIIcon, glyph: String)] = [
        "GameLoading": ("处理游戏启动和加载界面。", .symbol("hourglass"), "\u{f252}"),
        "AutoPick": ("选项不是NPC对话且不在黑名单时，自动按下 F 拾取/交互", .symbol("hand.wave"), "\u{f256}"),
        "AutoSkip": ("快速跳过剧情文本、自动选择选项、自动提交物品等", .fgi("\u{f075}"), "\u{f075}"),
        "AutoFish": ("半自动钓鱼需要手动抛竿（全自动钓鱼已迁移至独立任务下）", .fgi("\u{f578}"), "\u{f578}"),
        "AutoEat": ("检测角色红血状态，自动使用便携营养袋回复生命值", .fgi("\u{f0f1}"), "\u{f0f1}"),
        "QuickTeleport": ("在大地图上点击传送点（或列表中有传送点）时，自动点击传送", .fgi("\u{f3c5}"), "\u{f3c5}"),
        "MapMask": ("在遮罩窗口中显示大地图位置与标点信息", .fgi("\u{f279}"), "\u{f279}"),
        "SkillCd": ("在头像旁显示角色元素战技剩余冷却时间", .symbol("timer"), "\u{f017}"),
    ]

    private func loadTriggerStatesFromCore() async {
        guard let supervisor = betterGICoreSupervisor else { return }
        do {
            let states = try await supervisor.listTriggers()
            features = states.sorted { $0.priority > $1.priority }.map { state in
                let presentation = Self.triggerPresentation[state.name]
                return MacGIFeature(
                    id: state.name,
                    name: state.displayName,
                    detail: presentation?.detail ?? "BetterGI C# Core 实时触发器。",
                    statusText: "C# Core · P\(state.priority)\(state.exclusive ? " · Exclusive" : "")",
                    icon: presentation?.icon ?? .symbol("bolt"),
                    isEnabled: state.enabled,
                    canSetEnabled: state.canSetEnabled,
                    settingsAvailable: state.settingsAvailable,
                    autoHangoutEventEnabled: state.autoHangoutEventEnabled
                )
            }
            let autoPickSettings = try await supervisor.autoPickTriggerSettings()
            autoPickTriggerSettings = autoPickSettings
            autoPickExactBlackListDraft = autoPickSettings.exactBlackList
            autoPickFuzzyBlackListDraft = autoPickSettings.fuzzyBlackList
            autoPickWhiteListDraft = autoPickSettings.whiteList
            autoPickWhitelistModePickListDraft = autoPickSettings.whitelistModePickList
            autoPickWhitelistModeDoNotPickListDraft = autoPickSettings.whitelistModeDoNotPickList
            let autoSkipSettings = try await supervisor.autoSkipTriggerSettings()
            autoSkipTriggerSettings = autoSkipSettings
            autoSkipCustomPriorityOptionsDraft = autoSkipSettings.customPriorityOptions
            autoEatTriggerSettings = try await supervisor.autoEatTriggerSettings()
            quickTeleportTriggerSettings = try await supervisor.quickTeleportTriggerSettings()
            mapMaskTriggerSettings = try await supervisor.mapMaskTriggerSettings()
            let skillCdSettings = try await supervisor.skillCdTriggerSettings()
            skillCdTriggerSettings = skillCdSettings
            applySkillCdDrafts(skillCdSettings)
        } catch {
            features = []
            autoPickTriggerSettings = nil
            autoSkipTriggerSettings = nil
            autoEatTriggerSettings = nil
            quickTeleportTriggerSettings = nil
            mapMaskTriggerSettings = nil
            skillCdTriggerSettings = nil
            mapMaskPickerSettings = nil
            mapMaskLabelCategories = []
            mapMaskSelectedLabelIDs = []
            mapMaskCatalogLoaded = false
            addLog(.error, "BetterGI Core trigger catalog failed: \(error.localizedDescription)")
        }
    }

    func saveAutoPickTriggerConfiguration(
        ocrEngine: String? = nil,
        fastModeEnabled: Bool? = nil,
        mode: String? = nil,
        blacklistModePickEnabled: Bool? = nil,
        whitelistModeDoNotPickEnabled: Bool? = nil,
        pickKey: String? = nil
    ) {
        guard let current = autoPickTriggerSettings else { return }
        saveAutoPickTriggerSettings(.init(
            ocrEngine: ocrEngine ?? current.ocrEngine,
            ocrEngineOptions: current.ocrEngineOptions,
            fastModeEnabled: fastModeEnabled ?? current.fastModeEnabled,
            mode: mode ?? current.mode,
            modeOptions: current.modeOptions,
            blacklistModePickEnabled: blacklistModePickEnabled ?? current.blacklistModePickEnabled,
            exactBlackList: current.exactBlackList,
            fuzzyBlackList: current.fuzzyBlackList,
            whitelistModeDoNotPickEnabled: whitelistModeDoNotPickEnabled ?? current.whitelistModeDoNotPickEnabled,
            whiteList: current.whiteList,
            whitelistModePickList: current.whitelistModePickList,
            whitelistModeDoNotPickList: current.whitelistModeDoNotPickList,
            pickKey: pickKey ?? current.pickKey,
            pickKeyOptions: current.pickKeyOptions))
    }

    func saveAutoPickBlackLists() {
        guard let current = autoPickTriggerSettings else { return }
        let exactDraft = autoPickExactBlackListDraft
        let fuzzyDraft = autoPickFuzzyBlackListDraft
        saveAutoPickTriggerSettings(.init(
            ocrEngine: current.ocrEngine, ocrEngineOptions: current.ocrEngineOptions,
            fastModeEnabled: current.fastModeEnabled,
            mode: current.mode, modeOptions: current.modeOptions,
            blacklistModePickEnabled: current.blacklistModePickEnabled,
            exactBlackList: exactDraft, fuzzyBlackList: fuzzyDraft,
            whitelistModeDoNotPickEnabled: current.whitelistModeDoNotPickEnabled,
            whiteList: current.whiteList,
            whitelistModePickList: current.whitelistModePickList,
            whitelistModeDoNotPickList: current.whitelistModeDoNotPickList,
            pickKey: current.pickKey, pickKeyOptions: current.pickKeyOptions)) { [weak self] saved in
                self?.autoPickExactBlackListDraft = saved.exactBlackList
                self?.autoPickFuzzyBlackListDraft = saved.fuzzyBlackList
            }
    }

    func saveAutoPickWhiteList() {
        guard let current = autoPickTriggerSettings else { return }
        let whiteDraft = autoPickWhiteListDraft
        saveAutoPickTriggerSettings(.init(
            ocrEngine: current.ocrEngine, ocrEngineOptions: current.ocrEngineOptions,
            fastModeEnabled: current.fastModeEnabled,
            mode: current.mode, modeOptions: current.modeOptions,
            blacklistModePickEnabled: current.blacklistModePickEnabled,
            exactBlackList: current.exactBlackList, fuzzyBlackList: current.fuzzyBlackList,
            whitelistModeDoNotPickEnabled: current.whitelistModeDoNotPickEnabled,
            whiteList: whiteDraft,
            whitelistModePickList: current.whitelistModePickList,
            whitelistModeDoNotPickList: current.whitelistModeDoNotPickList,
            pickKey: current.pickKey, pickKeyOptions: current.pickKeyOptions)) { [weak self] saved in
                self?.autoPickWhiteListDraft = saved.whiteList
            }
    }

    func saveAutoPickWhitelistModeLists() {
        guard let current = autoPickTriggerSettings else { return }
        let pickDraft = autoPickWhitelistModePickListDraft
        let doNotPickDraft = autoPickWhitelistModeDoNotPickListDraft
        saveAutoPickTriggerSettings(.init(
            ocrEngine: current.ocrEngine, ocrEngineOptions: current.ocrEngineOptions,
            fastModeEnabled: current.fastModeEnabled,
            mode: current.mode, modeOptions: current.modeOptions,
            blacklistModePickEnabled: current.blacklistModePickEnabled,
            exactBlackList: current.exactBlackList, fuzzyBlackList: current.fuzzyBlackList,
            whitelistModeDoNotPickEnabled: current.whitelistModeDoNotPickEnabled,
            whiteList: current.whiteList,
            whitelistModePickList: pickDraft,
            whitelistModeDoNotPickList: doNotPickDraft,
            pickKey: current.pickKey, pickKeyOptions: current.pickKeyOptions)) { [weak self] saved in
                self?.autoPickWhitelistModePickListDraft = saved.whitelistModePickList
                self?.autoPickWhitelistModeDoNotPickListDraft = saved.whitelistModeDoNotPickList
            }
    }

    private func saveAutoPickTriggerSettings(
        _ settings: BetterGICoreAutoPickTriggerSettings,
        afterSave: ((BetterGICoreAutoPickTriggerSettings) -> Void)? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            do {
                let saved = try await supervisor.saveAutoPickTriggerSettings(settings)
                self?.autoPickTriggerSettings = saved
                afterSave?(saved)
            } catch {
                self?.addLog(.error, "Core failed to save AutoPick settings: \(error.localizedDescription)")
            }
        }
    }

    func saveAutoSkipTriggerSettings(
        quicklySkipConversationsEnabled: Bool? = nil,
        afterChooseOptionSleepDelay: Int? = nil,
        autoWaitDialogueOptionVoiceEnabled: Bool? = nil,
        dialogueOptionVoiceMaxWaitSeconds: Int? = nil,
        beforeClickConfirmDelay: Int? = nil,
        autoGetDailyRewardsEnabled: Bool? = nil,
        autoReExploreEnabled: Bool? = nil,
        clickChatOption: String? = nil,
        customPriorityOptionsEnabled: Bool? = nil,
        customPriorityOptions: String? = nil,
        autoHangoutEventEnabled: Bool? = nil,
        autoHangoutCharacterChoose: String? = nil,
        autoHangoutEndChoose: String? = nil,
        autoHangoutChooseOptionSleepDelay: Int? = nil,
        autoHangoutPressSkipEnabled: Bool? = nil,
        submitGoodsEnabled: Bool? = nil,
        closePopupPagedEnabled: Bool? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor, let current = autoSkipTriggerSettings else { return }
        let next = BetterGICoreAutoSkipTriggerSettings(
            quicklySkipConversationsEnabled:
                quicklySkipConversationsEnabled ?? current.quicklySkipConversationsEnabled,
            afterChooseOptionSleepDelay:
                afterChooseOptionSleepDelay ?? current.afterChooseOptionSleepDelay,
            autoWaitDialogueOptionVoiceEnabled:
                autoWaitDialogueOptionVoiceEnabled ?? current.autoWaitDialogueOptionVoiceEnabled,
            dialogueOptionVoiceMaxWaitSeconds:
                dialogueOptionVoiceMaxWaitSeconds ?? current.dialogueOptionVoiceMaxWaitSeconds,
            beforeClickConfirmDelay: beforeClickConfirmDelay ?? current.beforeClickConfirmDelay,
            autoGetDailyRewardsEnabled:
                autoGetDailyRewardsEnabled ?? current.autoGetDailyRewardsEnabled,
            autoReExploreEnabled: autoReExploreEnabled ?? current.autoReExploreEnabled,
            clickChatOption: clickChatOption ?? current.clickChatOption,
            clickChatOptionOptions: current.clickChatOptionOptions,
            customPriorityOptionsEnabled:
                customPriorityOptionsEnabled ?? current.customPriorityOptionsEnabled,
            customPriorityOptions: customPriorityOptions ?? current.customPriorityOptions,
            autoHangoutEventEnabled: autoHangoutEventEnabled ?? current.autoHangoutEventEnabled,
            autoHangoutCharacterChoose: autoHangoutCharacterChoose ?? current.autoHangoutCharacterChoose,
            autoHangoutCharacters: current.autoHangoutCharacters,
            autoHangoutEndings: current.autoHangoutEndings,
            autoHangoutEndChoose: autoHangoutEndChoose ?? current.autoHangoutEndChoose,
            autoHangoutChooseOptionSleepDelay:
                autoHangoutChooseOptionSleepDelay ?? current.autoHangoutChooseOptionSleepDelay,
            autoHangoutPressSkipEnabled:
                autoHangoutPressSkipEnabled ?? current.autoHangoutPressSkipEnabled,
            submitGoodsEnabled: submitGoodsEnabled ?? current.submitGoodsEnabled,
            closePopupPagedEnabled: closePopupPagedEnabled ?? current.closePopupPagedEnabled)
        Task { [weak self] in
            do {
                self?.autoSkipTriggerSettings = try await supervisor.saveAutoSkipTriggerSettings(next)
            } catch {
                self?.addLog(.error, "Core failed to save AutoSkip settings: \(error.localizedDescription)")
            }
        }
    }

    func saveAutoSkipCustomPriorityOptions() {
        let draft = autoSkipCustomPriorityOptionsDraft
        saveAutoSkipTriggerSettings(customPriorityOptions: draft)
    }

    func saveAutoEatTriggerSettings(checkInterval: Int? = nil, eatInterval: Int? = nil) {
        guard let supervisor = betterGICoreSupervisor, let current = autoEatTriggerSettings else { return }
        let next = BetterGICoreAutoEatTriggerSettings(
            checkInterval: checkInterval ?? current.checkInterval,
            eatInterval: eatInterval ?? current.eatInterval)
        Task { [weak self] in
            do { self?.autoEatTriggerSettings = try await supervisor.saveAutoEatTriggerSettings(next) }
            catch { self?.addLog(.error, "Core failed to save AutoEat settings: \(error.localizedDescription)") }
        }
    }

    func saveQuickTeleportTriggerSettings(
        teleportListClickDelay: Int? = nil,
        waitTeleportPanelDelay: Int? = nil,
        hotkeyTpEnabled: Bool? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor, let current = quickTeleportTriggerSettings else { return }
        let next = BetterGICoreQuickTeleportTriggerSettings(
            teleportListClickDelay: teleportListClickDelay ?? current.teleportListClickDelay,
            waitTeleportPanelDelay: waitTeleportPanelDelay ?? current.waitTeleportPanelDelay,
            hotkeyTpEnabled: hotkeyTpEnabled ?? current.hotkeyTpEnabled)
        Task { [weak self] in
            do { self?.quickTeleportTriggerSettings = try await supervisor.saveQuickTeleportTriggerSettings(next) }
            catch { self?.addLog(.error, "Core failed to save QuickTeleport settings: \(error.localizedDescription)") }
        }
    }

    func saveMapMaskTriggerSettings(
        miniMapMaskEnabled: Bool
    ) {
        guard let supervisor = betterGICoreSupervisor, mapMaskTriggerSettings != nil else { return }
        let next = BetterGICoreMapMaskTriggerSettings(
            miniMapMaskEnabled: miniMapMaskEnabled)
        Task { [weak self] in
            do {
                self?.mapMaskTriggerSettings = try await supervisor.saveMapMaskTriggerSettings(next)
            } catch {
                self?.addLog(.error, "Core failed to save MapMask settings: \(error.localizedDescription)")
            }
        }
    }

    func saveSkillCdTriggerSettings(
        customCdList: [BetterGICoreSkillCdRule]? = nil,
        triggerOnSkillUse: Bool? = nil,
        hideWhenZero: Bool? = nil,
        pX: Double? = nil,
        pY: Double? = nil,
        gap: Double? = nil,
        scale: Double? = nil,
        textNormalColor: String? = nil,
        backgroundNormalColor: String? = nil,
        textReadyColor: String? = nil,
        backgroundReadyColor: String? = nil,
        refreshDrafts: Bool = false
    ) {
        guard let supervisor = betterGICoreSupervisor, let current = skillCdTriggerSettings else { return }
        let next = BetterGICoreSkillCdTriggerSettings(
            customCdList: customCdList ?? current.customCdList,
            triggerOnSkillUse: triggerOnSkillUse ?? current.triggerOnSkillUse,
            hideWhenZero: hideWhenZero ?? current.hideWhenZero,
            pX: pX ?? current.pX,
            pY: pY ?? current.pY,
            gap: gap ?? current.gap,
            scale: scale ?? current.scale,
            textNormalColor: textNormalColor ?? current.textNormalColor,
            backgroundNormalColor: backgroundNormalColor ?? current.backgroundNormalColor,
            textReadyColor: textReadyColor ?? current.textReadyColor,
            backgroundReadyColor: backgroundReadyColor ?? current.backgroundReadyColor)
        Task { [weak self] in
            do {
                let saved = try await supervisor.saveSkillCdTriggerSettings(next)
                self?.skillCdTriggerSettings = saved
                if refreshDrafts { self?.applySkillCdDrafts(saved) }
            } catch {
                self?.addLog(.error, "Core failed to save SkillCd settings: \(error.localizedDescription)")
            }
        }
    }

    func addSkillCdRule() {
        skillCdRulesDraft.append(.init(roleName: "", cdValueText: ""))
    }

    func removeSkillCdRule(at index: Int) {
        guard skillCdRulesDraft.indices.contains(index) else { return }
        skillCdRulesDraft.remove(at: index)
    }

    func saveSkillCdRules() {
        saveSkillCdTriggerSettings(customCdList: skillCdRulesDraft, refreshDrafts: true)
    }

    func saveSkillCdColors() {
        saveSkillCdTriggerSettings(
            textNormalColor: skillCdTextNormalColorDraft,
            backgroundNormalColor: skillCdBackgroundNormalColorDraft,
            textReadyColor: skillCdTextReadyColorDraft,
            backgroundReadyColor: skillCdBackgroundReadyColorDraft,
            refreshDrafts: true)
    }

    private func applySkillCdDrafts(_ settings: BetterGICoreSkillCdTriggerSettings) {
        skillCdRulesDraft = settings.customCdList.isEmpty
            ? [.init(roleName: "", cdValueText: "")]
            : settings.customCdList
        skillCdTextNormalColorDraft = settings.textNormalColor
        skillCdBackgroundNormalColorDraft = settings.backgroundNormalColor
        skillCdTextReadyColorDraft = settings.textReadyColor
        skillCdBackgroundReadyColorDraft = settings.backgroundReadyColor
    }

    func toggleMapMaskPicker() {
        guard coreOverlayStore.state.isInBigMapUI else {
            isMapMaskPickerOpen = false
            return
        }
        isMapMaskPickerOpen.toggle()
        if isMapMaskPickerOpen {
            Task { [weak self] in await self?.ensureMapMaskCatalogLoaded() }
        }
    }

    func closeMapMaskPicker() {
        isMapMaskPickerOpen = false
    }

    func setAllMapMaskPointsHidden(_ hidden: Bool) {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            do {
                try await supervisor.setAllMapMaskPointsHidden(hidden)
            } catch {
                self?.addLog(
                    .error,
                    "Core failed to update MapMask point visibility: \(error.localizedDescription)")
            }
        }
    }

    func setMapMaskPointHidden(_ pointID: String, hidden: Bool) {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            do {
                try await supervisor.setMapMaskPointHidden(pointID, hidden: hidden)
            } catch {
                self?.addLog(
                    .error,
                    "Core failed to update MapMask point visibility: \(error.localizedDescription)")
            }
        }
    }

    func showMapMaskPointDetail(_ pointID: String) {
        guard let supervisor = betterGICoreSupervisor else { return }
        mapMaskPointDetailRequestRevision += 1
        let revision = mapMaskPointDetailRequestRevision
        selectedMapMaskPointID = pointID
        mapMaskPointDetail = nil
        mapMaskPointDetailLoading = true
        mapMaskPointDetailError = nil
        Task { [weak self] in
            do {
                let detail = try await supervisor.mapMaskPointInfo(pointID)
                guard let self,
                      revision == self.mapMaskPointDetailRequestRevision,
                      self.selectedMapMaskPointID == pointID else {
                    return
                }
                self.mapMaskPointDetail = detail
                self.mapMaskPointDetailLoading = false
            } catch {
                guard let self,
                      revision == self.mapMaskPointDetailRequestRevision,
                      self.selectedMapMaskPointID == pointID else {
                    return
                }
                self.mapMaskPointDetailLoading = false
                self.mapMaskPointDetailError = "查询失败"
                self.addLog(
                    .error,
                    "Core failed to load MapMask point detail: \(error.localizedDescription)")
            }
        }
    }

    func closeMapMaskPointDetail() {
        mapMaskPointDetailRequestRevision += 1
        selectedMapMaskPointID = nil
        mapMaskPointDetail = nil
        mapMaskPointDetailLoading = false
        mapMaskPointDetailError = nil
    }

    func openMapMaskPointLink(_ value: String) {
        let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = text.hasPrefix("//") ? "https:\(text)"
            : text.lowercased().hasPrefix("www.") ? "https://\(text)"
            : text
        guard let url = URL(string: normalized),
              ["http", "https"].contains(url.scheme?.lowercased() ?? ""),
              NSWorkspace.shared.open(url) else {
            addLog(.error, "MapMask point link is invalid: \(value)")
            return
        }
    }

    func saveMapMaskPickerSettings(
        mapPointApiProvider: String? = nil,
        hoYoLabLanguage: String? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor, let current = mapMaskPickerSettings else { return }
        closeMapMaskPointDetail()
        let next = BetterGICoreMapMaskPickerSettings(
            mapPointApiProvider: mapPointApiProvider ?? current.mapPointApiProvider,
            mapPointApiProviderOptions: current.mapPointApiProviderOptions,
            hoYoLabLanguage: hoYoLabLanguage ?? current.hoYoLabLanguage,
            hoYoLabLanguageOptions: current.hoYoLabLanguageOptions)
        Task { [weak self] in
            do {
                self?.mapMaskPickerSettings = try await supervisor.saveMapMaskPickerSettings(next)
                self?.mapMaskCatalogLoaded = false
                await self?.loadMapMaskCatalogFromCore()
            } catch {
                self?.addLog(.error, "Core failed to save MapMask picker settings: \(error.localizedDescription)")
            }
        }
    }

    func setMapMaskLabel(_ id: String, selected: Bool) {
        guard let supervisor = betterGICoreSupervisor else { return }
        if selected {
            mapMaskSelectedLabelIDs.insert(id)
        } else {
            mapMaskSelectedLabelIDs.remove(id)
        }
        guard mapMaskSelectionSaveTask == nil else { return }
        mapMaskSelectionSaveTask = Task { [weak self] in
            await self?.flushMapMaskSelection(to: supervisor)
        }
    }

    private func flushMapMaskSelection(to supervisor: BetterGICoreProcessSupervisor) async {
        while !Task.isCancelled {
            let requested = mapMaskSelectedLabelIDs
            do {
                let saved = try await supervisor.saveMapMaskPointSelection(requested)
                confirmedMapMaskSelectedLabelIDs = saved
                if mapMaskSelectedLabelIDs == requested {
                    mapMaskSelectedLabelIDs = saved
                    mapMaskSelectionSaveTask = nil
                    return
                }
            } catch {
                addLog(.error, "Core failed to save MapMask selection: \(error.localizedDescription)")
                if mapMaskSelectedLabelIDs == requested {
                    mapMaskSelectedLabelIDs = confirmedMapMaskSelectedLabelIDs
                    mapMaskSelectionSaveTask = nil
                    return
                }
            }
        }
        mapMaskSelectionSaveTask = nil
    }

    func ensureMapMaskCatalogLoaded() async {
        guard !mapMaskCatalogLoaded, !mapMaskCatalogLoading else { return }
        await loadMapMaskCatalogFromCore()
    }

    private func loadMapMaskCatalogFromCore() async {
        guard let supervisor = betterGICoreSupervisor else { return }
        mapMaskCatalogLoading = true
        defer { mapMaskCatalogLoading = false }
        do {
            if mapMaskPickerSettings == nil {
                mapMaskPickerSettings = try await supervisor.mapMaskPickerSettings()
            }
            mapMaskLabelCategories = try await supervisor.mapMaskPointCatalog()
            mapMaskSelectedLabelIDs = try await supervisor.mapMaskPointSelection()
            confirmedMapMaskSelectedLabelIDs = mapMaskSelectedLabelIDs
            mapMaskCatalogLoaded = true
        } catch {
            mapMaskLabelCategories = []
            mapMaskSelectedLabelIDs = []
            confirmedMapMaskSelectedLabelIDs = []
            mapMaskCatalogLoaded = false
            addLog(.error, "Core failed to load MapMask catalog: \(error.localizedDescription)")
        }
    }

    private func loadSoloTasksFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            soloTasks = []
            return
        }
        do {
            soloTasks = try await supervisor.listSoloTasks()
            soloTaskStatus = try await supervisor.soloTaskStatus()
            autoGeniusInvokationSettings = try await supervisor.autoGeniusInvokationSettings()
            autoCookSettings = try await supervisor.autoCookSettings()
            autoRedeemCodeSettings = try await supervisor.autoRedeemCodeSettings()
            getGridIconsSettings = try await supervisor.getGridIconsSettings()
            autoFishingSettings = try await supervisor.autoFishingSettings()
            let combo = try await supervisor.autoComboSettings()
            autoComboSettings = combo
            autoComboProviderDraft = combo.provider
            autoComboEndpointDraft = combo.planningLlmEndpoint
            autoComboModelDraft = combo.modelName
            autoComboAPIKeyDraft = combo.apiKey
            autoComboExtraPromptDraft = combo.extraPrompt
            autoWoodSettings = try await supervisor.autoWoodSettings()
            autoMusicGameSettings = try await supervisor.autoMusicGameSettings()
            autoBossSettings = try await supervisor.autoBossSettings()
            autoLeyLineOutcropSettings = try await supervisor.autoLeyLineOutcropSettings()
            autoStygianOnslaughtSettings = try await supervisor.autoStygianOnslaughtSettings()
            autoDomainSettings = try await supervisor.autoDomainSettings()
            autoArtifactSalvageSettings = try await supervisor.autoArtifactSalvageSettings()
            autoFightSettings = try await supervisor.autoFightSettings()
        } catch {
            soloTasks = []
            autoGeniusInvokationSettings = nil
            autoCookSettings = nil
            autoRedeemCodeSettings = nil
            getGridIconsSettings = nil
            autoFishingSettings = nil
            autoComboSettings = nil
            autoWoodSettings = nil
            autoMusicGameSettings = nil
            autoBossSettings = nil
            autoLeyLineOutcropSettings = nil
            autoStygianOnslaughtSettings = nil
            autoDomainSettings = nil
            autoArtifactSalvageSettings = nil
            autoFightSettings = nil
            addLog(.error, "BetterGI Core solo task catalog failed: \(error.localizedDescription)")
        }
    }

    private func loadCommonSettingsFromCore() async {
        guard let supervisor = betterGICoreSupervisor else {
            commonSettings = nil
            return
        }
        do {
            let settings = try await supervisor.commonSettings()
            commonSettings = settings
            overlayUidCoverEnabled = settings.screenshotUidCoverEnabled
        } catch {
            commonSettings = nil
            addLog(.error, "BetterGI Core common settings failed: \(error.localizedDescription)")
        }
    }

    func saveCommonSettings(
        screenshotEnabled: Bool? = nil,
        screenshotUidCoverEnabled: Bool? = nil,
        mainBackgroundEnabled: Bool? = nil,
        mainBackgroundOpacity: Double? = nil,
        mainBackgroundStretch: String? = nil,
        gameCultureInfoName: String? = nil,
        uiCultureInfoName: String? = nil,
        mapMatchingMethod: String? = nil,
        autoFetchDispatchCountry: String? = nil,
        serverTimeZoneOffsetHours: Int? = nil,
        autoRestartEnabled: Bool? = nil,
        autoRestartFailureCount: Int? = nil,
        autoRestartGameTogether: Bool? = nil,
        fightFailureExceptional: Bool? = nil,
        pathingFailureExceptional: Bool? = nil,
        farmingPlanEnabled: Bool? = nil,
        farmingDailyEliteCap: Int? = nil,
        farmingDailyMobCap: Int? = nil,
        miyousheDataEnabled: Bool? = nil,
        miyousheDailyEliteCap: Int? = nil,
        miyousheDailyMobCap: Int? = nil,
        miyousheCookie: String? = nil,
        miyousheLogSyncCookie: Bool? = nil,
        autoUpdateSubscribedScripts: Bool? = nil,
        autoUpdateBeforeCommandLineRun: Bool? = nil,
        scriptRepositoryChannel: String? = nil,
        scriptRepositoryCustomURL: String? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor,
              let current = commonSettings else { return }
        let next = BetterGICoreCommonSettings(
            screenshotEnabled: screenshotEnabled ?? current.screenshotEnabled,
            screenshotUidCoverEnabled:
                screenshotUidCoverEnabled ?? current.screenshotUidCoverEnabled,
            mainBackgroundEnabled:
                mainBackgroundEnabled ?? current.mainBackgroundEnabled,
            mainBackgroundImagePath: current.mainBackgroundImagePath,
            mainBackgroundOpacity:
                mainBackgroundOpacity ?? current.mainBackgroundOpacity,
            mainBackgroundStretch:
                mainBackgroundStretch ?? current.mainBackgroundStretch,
            mainBackgroundStretchOptions: current.mainBackgroundStretchOptions,
            gameCultureInfoName:
                gameCultureInfoName ?? current.gameCultureInfoName,
            gameCultureOptions: current.gameCultureOptions,
            uiCultureInfoName:
                uiCultureInfoName ?? current.uiCultureInfoName,
            cultureOptions: current.cultureOptions,
            mapMatchingMethod:
                mapMatchingMethod ?? current.mapMatchingMethod,
            mapMatchingMethodOptions: current.mapMatchingMethodOptions,
            autoFetchDispatchCountry:
                autoFetchDispatchCountry ?? current.autoFetchDispatchCountry,
            autoFetchDispatchCountryOptions:
                current.autoFetchDispatchCountryOptions,
            serverTimeZoneOffsetHours:
                serverTimeZoneOffsetHours ?? current.serverTimeZoneOffsetHours,
            serverTimeZoneOffsetOptions: current.serverTimeZoneOffsetOptions,
            autoRestartEnabled:
                autoRestartEnabled ?? current.autoRestartEnabled,
            autoRestartFailureCount:
                autoRestartFailureCount ?? current.autoRestartFailureCount,
            autoRestartGameTogether:
                autoRestartGameTogether ?? current.autoRestartGameTogether,
            fightFailureExceptional:
                fightFailureExceptional ?? current.fightFailureExceptional,
            pathingFailureExceptional:
                pathingFailureExceptional ?? current.pathingFailureExceptional,
            farmingPlanEnabled:
                farmingPlanEnabled ?? current.farmingPlanEnabled,
            farmingDailyEliteCap:
                farmingDailyEliteCap ?? current.farmingDailyEliteCap,
            farmingDailyMobCap:
                farmingDailyMobCap ?? current.farmingDailyMobCap,
            miyousheDataEnabled:
                miyousheDataEnabled ?? current.miyousheDataEnabled,
            miyousheDailyEliteCap:
                miyousheDailyEliteCap ?? current.miyousheDailyEliteCap,
            miyousheDailyMobCap:
                miyousheDailyMobCap ?? current.miyousheDailyMobCap,
            miyousheCookie: miyousheCookie ?? current.miyousheCookie,
            miyousheLogSyncCookie:
                miyousheLogSyncCookie ?? current.miyousheLogSyncCookie,
            autoUpdateSubscribedScripts:
                autoUpdateSubscribedScripts ??
                current.autoUpdateSubscribedScripts,
            autoUpdateBeforeCommandLineRun:
                autoUpdateBeforeCommandLineRun ??
                current.autoUpdateBeforeCommandLineRun,
            scriptRepositoryChannel:
                scriptRepositoryChannel ?? current.scriptRepositoryChannel,
            scriptRepositoryChannelOptions:
                current.scriptRepositoryChannelOptions,
            scriptRepositoryChannelURLs:
                current.scriptRepositoryChannelURLs,
            scriptRepositoryCustomURL:
                scriptRepositoryCustomURL ??
                current.scriptRepositoryCustomURL)
        commonSettingsSaveRevision += 1
        let revision = commonSettingsSaveRevision
        let precedingSave = commonSettingsSaveTask
        commonSettings = next
        overlayUidCoverEnabled = next.screenshotUidCoverEnabled
        commonSettingsSaveTask = Task { [weak self] in
            await precedingSave?.value
            guard let self else { return }
            do {
                let saved = try await supervisor.saveCommonSettings(next)
                guard revision == self.commonSettingsSaveRevision else { return }
                self.commonSettings = saved
                self.overlayUidCoverEnabled = saved.screenshotUidCoverEnabled
                self.autoFishingSettings = try await supervisor.autoFishingSettings()
                self.soloTasks = try await supervisor.listSoloTasks()
            } catch {
                guard revision == self.commonSettingsSaveRevision else { return }
                self.addLog(.error,
                    "BetterGI Core common settings save failed: \(error.localizedDescription)")
                await self.loadCommonSettingsFromCore()
            }
        }
    }

    func selectMainBackgroundImage() {
        guard let supervisor = betterGICoreSupervisor else { return }
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .webP, .bmp]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.prompt = "选择背景图"
        guard panel.runModal() == .OK, let sourceURL = panel.url else { return }
        Task { [weak self] in
            guard let self else { return }
            do {
                self.commonSettings = try await supervisor.importMainBackground(
                    sourcePath: sourceURL.path)
            } catch {
                self.addLog(.error, "导入主窗口背景失败：\(error.localizedDescription)")
            }
        }
    }

    func clearMainBackgroundImage() {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            guard let self else { return }
            do {
                self.commonSettings = try await supervisor.clearMainBackground()
            } catch {
                self.addLog(.error, "清除主窗口背景失败：\(error.localizedDescription)")
            }
        }
    }

    func saveAutoGeniusInvokationSettings(
        strategyName: String? = nil, sleepDelay: Int? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor,
              let current = autoGeniusInvokationSettings else { return }
        let next = BetterGICoreAutoGeniusInvokationSettings(
            strategyName: strategyName ?? current.strategyName,
            strategyOptions: current.strategyOptions,
            sleepDelay: sleepDelay ?? current.sleepDelay)
        Task { [weak self] in
            do {
                self?.autoGeniusInvokationSettings =
                    try await supervisor.saveAutoGeniusInvokationSettings(next)
            } catch {
                self?.addLog(.error,
                    "AutoGeniusInvokation settings save failed: \(error.localizedDescription)")
            }
        }
    }

    func saveAutoCookSettings(checkIntervalMs: Int? = nil, stopWhenDetected: Bool? = nil) {
        guard let supervisor = betterGICoreSupervisor, let current = autoCookSettings else { return }
        let next = BetterGICoreAutoCookSettings(
            checkIntervalMs: checkIntervalMs ?? current.checkIntervalMs,
            stopTaskWhenRecoverButtonDetected:
                stopWhenDetected ?? current.stopTaskWhenRecoverButtonDetected
        )
        Task { [weak self] in
            guard let self else { return }
            do {
                self.autoCookSettings = try await supervisor.saveAutoCookSettings(next)
            } catch {
                self.addLog(.error, "AutoCook settings save failed: \(error.localizedDescription)")
            }
        }
    }

    func refreshAutoComboPresentation() async {
        guard let supervisor = betterGICoreSupervisor else { return }
        do { autoComboPresentation = try await supervisor.autoComboPresentation() }
        catch { autoComboPresentation = nil }
    }

    func fetchAutoComboModels() {
        guard let supervisor = betterGICoreSupervisor, !autoComboModelsLoading else { return }
        let provider = autoComboProviderDraft
        let endpoint = autoComboEndpointDraft
        let key = autoComboAPIKeyDraft
        autoComboModelsLoading = true
        Task { [weak self] in
            defer { self?.autoComboModelsLoading = false }
            do {
                let result = try await supervisor.autoComboModels(provider: provider, endpoint: endpoint, apiKey: key)
                guard self?.autoComboProviderDraft == provider, self?.autoComboEndpointDraft == endpoint,
                      self?.autoComboAPIKeyDraft == key else { return }
                if let correctedEndpoint = result.correctedEndpoint {
                    self?.autoComboEndpointDraft = correctedEndpoint
                }
                self?.autoComboModels = result.models
            } catch { self?.addLog(.error, "获取模型列表失败：\(error.localizedDescription)") }
        }
    }

    func saveAutoComboSettings() {
        guard let supervisor = betterGICoreSupervisor,
              autoComboSettings != nil, !autoComboSettingsSaving else { return }
        let next = BetterGICoreAutoComboSettings(
            provider: autoComboProviderDraft,
            planningLlmEndpoint: autoComboEndpointDraft,
            modelName: autoComboModelDraft,
            apiKey: autoComboAPIKeyDraft,
            extraPrompt: autoComboExtraPromptDraft)
        autoComboSettingsSaving = true
        Task { [weak self] in
            defer { self?.autoComboSettingsSaving = false }
            do {
                self?.autoComboSettings = try await supervisor.saveAutoComboSettings(next)
            } catch {
                self?.addLog(.error, "自动连招设置保存失败：\(error.localizedDescription)")
            }
        }
    }

    func saveAutoFishingSettings(
        autoThrowRodTimeOut: Int? = nil,
        wholeProcessTimeoutSeconds: Int? = nil,
        fishingTimePolicy: String? = nil,
        saveScreenshotOnKeyTick: Bool? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor,
              let current = autoFishingSettings else { return }
        let next = BetterGICoreAutoFishingSettings(
            autoThrowRodTimeOut: autoThrowRodTimeOut ?? current.autoThrowRodTimeOut,
            wholeProcessTimeoutSeconds:
                wholeProcessTimeoutSeconds ?? current.wholeProcessTimeoutSeconds,
            fishingTimePolicy: fishingTimePolicy ?? current.fishingTimePolicy,
            fishingTimePolicyOptions: current.fishingTimePolicyOptions,
            screenshotEnabled: current.screenshotEnabled,
            saveScreenshotOnKeyTick:
                saveScreenshotOnKeyTick ?? current.saveScreenshotOnKeyTick)
        Task { [weak self] in
            do {
                self?.autoFishingSettings = try await supervisor.saveAutoFishingSettings(next)
            } catch {
                self?.addLog(.error,
                    "AutoFishing settings save failed: \(error.localizedDescription)")
            }
        }
    }

    func saveAutoWoodSettings(
        roundNum: Int? = nil, dailyMaxCount: Int? = nil,
        useWonderlandRefresh: Bool? = nil, woodCountOcrEnabled: Bool? = nil,
        afterZSleepDelay: Int? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor, let current = autoWoodSettings else { return }
        let next = BetterGICoreAutoWoodSettings(
            roundNum: roundNum ?? current.roundNum,
            dailyMaxCount: dailyMaxCount ?? current.dailyMaxCount,
            useWonderlandRefresh: useWonderlandRefresh ?? current.useWonderlandRefresh,
            woodCountOcrEnabled: woodCountOcrEnabled ?? current.woodCountOcrEnabled,
            afterZSleepDelay: afterZSleepDelay ?? current.afterZSleepDelay)
        Task { [weak self] in
            do { self?.autoWoodSettings = try await supervisor.saveAutoWoodSettings(next) }
            catch { self?.addLog(.error, "AutoWood settings save failed: \(error.localizedDescription)") }
        }
    }

    func saveAutoMusicGameSettings(mustCanorusLevel: Bool? = nil, musicLevel: String? = nil) {
        guard let supervisor = betterGICoreSupervisor, let current = autoMusicGameSettings else { return }
        let next = BetterGICoreAutoMusicGameSettings(
            mustCanorusLevel: mustCanorusLevel ?? current.mustCanorusLevel,
            musicLevel: musicLevel ?? current.musicLevel,
            musicLevelOptions: current.musicLevelOptions)
        Task { [weak self] in
            do { self?.autoMusicGameSettings = try await supervisor.saveAutoMusicGameSettings(next) }
            catch { self?.addLog(.error, "AutoMusicGame settings save failed: \(error.localizedDescription)") }
        }
    }

    func saveAutoRedeemCodeSettings(clipboardListenerEnabled: Bool) {
        guard let supervisor = betterGICoreSupervisor else { return }
        let next = BetterGICoreAutoRedeemCodeSettings(
            clipboardListenerEnabled: clipboardListenerEnabled)
        Task { [weak self] in
            do {
                self?.autoRedeemCodeSettings =
                    try await supervisor.saveAutoRedeemCodeSettings(next)
            } catch {
                self?.addLog(
                    .error,
                    "AutoRedeemCode settings save failed: \(error.localizedDescription)")
            }
        }
    }

    func saveGetGridIconsSettings(
        gridName: String? = nil,
        starAsSuffix: Bool? = nil,
        lvAsSuffix: Bool? = nil,
        maxNumToGet: Int? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor,
              let current = getGridIconsSettings else { return }
        let next = BetterGICoreGetGridIconsSettings(
            gridName: gridName ?? current.gridName,
            gridNameOptions: current.gridNameOptions,
            starAsSuffix: starAsSuffix ?? current.starAsSuffix,
            lvAsSuffix: lvAsSuffix ?? current.lvAsSuffix,
            maxNumToGet: maxNumToGet ?? current.maxNumToGet)
        Task { [weak self] in
            do {
                self?.getGridIconsSettings =
                    try await supervisor.saveGetGridIconsSettings(next)
            } catch {
                self?.addLog(
                    .error,
                    "GetGridIcons settings save failed: \(error.localizedDescription)")
            }
        }
    }

    func applicationDidBecomeActive() {
        guard didHandleInitialApplicationActivation else {
            didHandleInitialApplicationActivation = true
            return
        }
        guard scriptSubscriptionClipboardPrompt == nil,
              redeemCodeClipboardPrompt == nil,
              let text = NSPasteboard.general.string(forType: .string),
              !text.isEmpty,
              text.count <= 1_000 else {
            return
        }
        guard let supervisor = betterGICoreSupervisor else {
            presentRedeemCodeClipboardPrompt(text)
            return
        }
        Task { [weak self] in
            do {
                let preview = try await supervisor
                    .inspectScriptRepositoryClipboard(text)
                guard let self,
                      self.scriptSubscriptionClipboardPrompt == nil,
                      self.redeemCodeClipboardPrompt == nil else {
                    return
                }
                if preview.recognized {
                    self.scriptSubscriptionClipboardPrompt = .init(
                        sourceText: text,
                        paths: preview.paths)
                } else {
                    self.presentRedeemCodeClipboardPrompt(text)
                }
            } catch {
                self?.presentRedeemCodeClipboardPrompt(text)
            }
        }
    }

    func dismissScriptSubscriptionClipboardPrompt() {
        clearClipboardIfMatching(scriptSubscriptionClipboardPrompt?.sourceText)
        scriptSubscriptionClipboardPrompt = nil
    }

    func acceptScriptSubscriptionClipboardPrompt() {
        guard let prompt = scriptSubscriptionClipboardPrompt,
              let supervisor = betterGICoreSupervisor else {
            dismissScriptSubscriptionClipboardPrompt()
            return
        }
        clearClipboardIfMatching(prompt.sourceText)
        scriptSubscriptionClipboardPrompt = nil
        Task { [weak self] in
            do {
                let count = try await supervisor
                    .importScriptRepositoryURI(prompt.sourceText)
                await self?.loadSchedulerGroupsFromCore()
                self?.addLog(.info, "已从剪贴板订阅并安装 \(count) 个脚本项目。")
            } catch {
                self?.addLog(
                    .error,
                    "剪贴板脚本订阅导入失败：\(error.localizedDescription)")
            }
        }
    }

    private func presentRedeemCodeClipboardPrompt(_ text: String) {
        guard autoRedeemCodeSettings?.clipboardListenerEnabled == true,
              !dismissedRedeemCodeClipboardTexts.contains(text) else {
            return
        }
        let codes = RedeemCodeClipboardPolicy.extractCodes(from: text)
        guard !codes.isEmpty else { return }
        redeemCodeClipboardDraft = codes.joined(separator: "\n")
        redeemCodeClipboardPrompt = RedeemCodeClipboardPrompt(sourceText: text)
    }

    private func clearClipboardIfMatching(_ sourceText: String?) {
        guard let sourceText,
              NSPasteboard.general.string(forType: .string) == sourceText else {
            return
        }
        NSPasteboard.general.clearContents()
    }

    func dismissRedeemCodeClipboardPrompt() {
        if let sourceText = redeemCodeClipboardPrompt?.sourceText {
            if dismissedRedeemCodeClipboardTexts.count > 10 {
                dismissedRedeemCodeClipboardTexts.removeAll()
            }
            dismissedRedeemCodeClipboardTexts.insert(sourceText)
        }
        redeemCodeClipboardPrompt = nil
        redeemCodeClipboardDraft = ""
    }

    func acceptRedeemCodeClipboardPrompt() {
        let codes = redeemCodeClipboardDraft
            .split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !codes.isEmpty else {
            dismissRedeemCodeClipboardPrompt()
            return
        }
        NSPasteboard.general.clearContents()
        redeemCodeClipboardPrompt = nil
        redeemCodeClipboardDraft = ""
        toggleSoloTask("AutoRedeemCode", inputText: codes.joined(separator: "\n"))
    }

    func saveAutoBossSettings(
        bossName: String? = nil, strategyName: String? = nil, teamName: String? = nil,
        specifyRunCount: Bool? = nil, runCount: Int? = nil,
        useTransientResin: Bool? = nil, useFragileResin: Bool? = nil,
        returnToStatueAfterEachRound: Bool? = nil,
        rewardRecognitionEnabled: Bool? = nil, reviveRetryCount: Int? = nil,
        timeout: Int? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor, let current = autoBossSettings else { return }
        let next = BetterGICoreAutoBossSettings(
            bossName: bossName ?? current.bossName, bossOptions: current.bossOptions,
            strategyName: strategyName ?? current.strategyName,
            strategyOptions: current.strategyOptions, teamName: teamName ?? current.teamName,
            specifyRunCount: specifyRunCount ?? current.specifyRunCount,
            runCount: runCount ?? current.runCount,
            useTransientResin: useTransientResin ?? current.useTransientResin,
            useFragileResin: useFragileResin ?? current.useFragileResin,
            returnToStatueAfterEachRound:
                returnToStatueAfterEachRound ?? current.returnToStatueAfterEachRound,
            rewardRecognitionEnabled:
                rewardRecognitionEnabled ?? current.rewardRecognitionEnabled,
            reviveRetryCount: reviveRetryCount ?? current.reviveRetryCount,
            timeout: timeout ?? current.timeout)
        Task { [weak self] in
            do { self?.autoBossSettings = try await supervisor.saveAutoBossSettings(next) }
            catch { self?.addLog(.error, "AutoBoss settings save failed: \(error.localizedDescription)") }
        }
    }

    func saveAutoLeyLineOutcropSettings(
        leyLineOutcropType: String? = nil, country: String? = nil,
        strategyName: String? = nil, actionSchedulerByCd: String? = nil,
        seekEnemyEnabled: Bool? = nil, seekEnemyRotaryFactor: Int? = nil,
        seekEnemyIntervalSeconds: Int? = nil, kazuhaPickupEnabled: Bool? = nil,
        qinDoublePickUp: Bool? = nil, scanDropsAfterRewardEnabled: Bool? = nil,
        scanDropsAfterRewardSeconds: Int? = nil, isResinExhaustionMode: Bool? = nil,
        openModeCountMin: Bool? = nil, count: Int? = nil,
        useTransientResin: Bool? = nil, useFragileResin: Bool? = nil,
        team: String? = nil, friendshipTeam: String? = nil, timeout: Int? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor,
              let current = autoLeyLineOutcropSettings else { return }
        let next = BetterGICoreAutoLeyLineOutcropSettings(
            leyLineOutcropType: leyLineOutcropType ?? current.leyLineOutcropType,
            leyLineOutcropTypeOptions: current.leyLineOutcropTypeOptions,
            country: country ?? current.country, countryOptions: current.countryOptions,
            strategyName: strategyName ?? current.strategyName,
            strategyOptions: current.strategyOptions,
            actionSchedulerByCd: actionSchedulerByCd ?? current.actionSchedulerByCd,
            seekEnemyEnabled: seekEnemyEnabled ?? current.seekEnemyEnabled,
            seekEnemyRotaryFactor:
                seekEnemyRotaryFactor ?? current.seekEnemyRotaryFactor,
            seekEnemyIntervalSeconds:
                seekEnemyIntervalSeconds ?? current.seekEnemyIntervalSeconds,
            kazuhaPickupEnabled: kazuhaPickupEnabled ?? current.kazuhaPickupEnabled,
            qinDoublePickUp: qinDoublePickUp ?? current.qinDoublePickUp,
            scanDropsAfterRewardEnabled:
                scanDropsAfterRewardEnabled ?? current.scanDropsAfterRewardEnabled,
            scanDropsAfterRewardSeconds:
                scanDropsAfterRewardSeconds ?? current.scanDropsAfterRewardSeconds,
            isResinExhaustionMode:
                isResinExhaustionMode ?? current.isResinExhaustionMode,
            openModeCountMin: openModeCountMin ?? current.openModeCountMin,
            count: count ?? current.count,
            useTransientResin: useTransientResin ?? current.useTransientResin,
            useFragileResin: useFragileResin ?? current.useFragileResin,
            team: team ?? current.team,
            friendshipTeam: friendshipTeam ?? current.friendshipTeam,
            timeout: timeout ?? current.timeout)
        Task { [weak self] in
            do {
                self?.autoLeyLineOutcropSettings =
                    try await supervisor.saveAutoLeyLineOutcropSettings(next)
            } catch {
                self?.addLog(.error,
                    "AutoLeyLineOutcrop settings save failed: \(error.localizedDescription)")
            }
        }
    }

    func saveAutoStygianOnslaughtSettings(
        strategyName: String? = nil, bossNum: Int? = nil,
        fightTeamName: String? = nil, specifyResinUse: Bool? = nil,
        originalResinUseCount: Int? = nil, condensedResinUseCount: Int? = nil,
        transientResinUseCount: Int? = nil, fragileResinUseCount: Int? = nil,
        autoArtifactSalvage: Bool? = nil, maxArtifactStar: String? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor,
              let current = autoStygianOnslaughtSettings else { return }
        let next = BetterGICoreAutoStygianOnslaughtSettings(
            strategyName: strategyName ?? current.strategyName,
            strategyOptions: current.strategyOptions,
            bossNum: bossNum ?? current.bossNum,
            bossNumOptions: current.bossNumOptions,
            fightTeamName: fightTeamName ?? current.fightTeamName,
            specifyResinUse: specifyResinUse ?? current.specifyResinUse,
            originalResinUseCount: originalResinUseCount ?? current.originalResinUseCount,
            condensedResinUseCount: condensedResinUseCount ?? current.condensedResinUseCount,
            transientResinUseCount: transientResinUseCount ?? current.transientResinUseCount,
            fragileResinUseCount: fragileResinUseCount ?? current.fragileResinUseCount,
            autoArtifactSalvage: autoArtifactSalvage ?? current.autoArtifactSalvage,
            maxArtifactStar: maxArtifactStar ?? current.maxArtifactStar,
            maxArtifactStarOptions: current.maxArtifactStarOptions)
        Task { [weak self] in
            do {
                self?.autoStygianOnslaughtSettings =
                    try await supervisor.saveAutoStygianOnslaughtSettings(next)
            } catch {
                self?.addLog(.error,
                    "AutoStygianOnslaught settings save failed: \(error.localizedDescription)")
            }
        }
    }

    func saveAutoDomainSettings(
        strategyName: String? = nil, partyName: String? = nil, domainName: String? = nil,
        specifyResinUse: Bool? = nil, originalResinUseCount: Int? = nil,
        condensedResinUseCount: Int? = nil, transientResinUseCount: Int? = nil,
        fragileResinUseCount: Int? = nil, autoArtifactSalvage: Bool? = nil,
        maxArtifactStar: String? = nil, fightEndDelay: Double? = nil,
        shortMovement: Bool? = nil, walkToF: Bool? = nil,
        leftRightMoveTimes: Int? = nil, autoEat: Bool? = nil,
        rewardRecognitionEnabled: Bool? = nil, reviveRetryCount: Int? = nil,
        trainingGuideCalculateRunsEnabled: Bool? = nil,
        trainingGuideRunPreference: Int? = nil,
        trainingGuideCraftingBonusReservePercent: Int? = nil,
        trainingGuideRewardRecognitionEnabled: Bool? = nil,
        trainingGuideRewardFailureBudgetEnabled: Bool? = nil,
        trainingGuideDiagnosticsEnabled: Bool? = nil,
        trainingGuideLowARAdaptationEnabled: Bool? = nil,
        trainingGuideFallbackDomainName: String? = nil,
        trainingGuideFallbackSundaySelectedValue: String? = nil,
        originalResin20UseCount: Int? = nil,
        originalResin40UseCount: Int? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor, let current = autoDomainSettings else { return }
        let next = BetterGICoreAutoDomainSettings(
            strategyName: strategyName ?? current.strategyName,
            strategyOptions: current.strategyOptions,
            partyName: partyName ?? current.partyName,
            domainName: domainName ?? current.domainName, domainOptions: current.domainOptions,
            specifyResinUse: specifyResinUse ?? current.specifyResinUse,
            originalResinUseCount: originalResinUseCount ?? current.originalResinUseCount,
            condensedResinUseCount: condensedResinUseCount ?? current.condensedResinUseCount,
            transientResinUseCount: transientResinUseCount ?? current.transientResinUseCount,
            fragileResinUseCount: fragileResinUseCount ?? current.fragileResinUseCount,
            autoArtifactSalvage: autoArtifactSalvage ?? current.autoArtifactSalvage,
            maxArtifactStar: maxArtifactStar ?? current.maxArtifactStar,
            maxArtifactStarOptions: current.maxArtifactStarOptions,
            fightEndDelay: fightEndDelay ?? current.fightEndDelay,
            shortMovement: shortMovement ?? current.shortMovement,
            walkToF: walkToF ?? current.walkToF,
            leftRightMoveTimes: leftRightMoveTimes ?? current.leftRightMoveTimes,
            autoEat: autoEat ?? current.autoEat,
            rewardRecognitionEnabled:
                rewardRecognitionEnabled ?? current.rewardRecognitionEnabled,
            reviveRetryCount: reviveRetryCount ?? current.reviveRetryCount,
            trainingGuideCalculateRunsEnabled: trainingGuideCalculateRunsEnabled ?? current.trainingGuideCalculateRunsEnabled,
            trainingGuideRunPreference: trainingGuideRunPreference ?? current.trainingGuideRunPreference,
            trainingGuideCraftingBonusReservePercent: trainingGuideCraftingBonusReservePercent ?? current.trainingGuideCraftingBonusReservePercent,
            trainingGuideRewardRecognitionEnabled: trainingGuideRewardRecognitionEnabled ?? current.trainingGuideRewardRecognitionEnabled,
            trainingGuideRewardFailureBudgetEnabled: trainingGuideRewardFailureBudgetEnabled ?? current.trainingGuideRewardFailureBudgetEnabled,
            trainingGuideDiagnosticsEnabled: trainingGuideDiagnosticsEnabled ?? current.trainingGuideDiagnosticsEnabled,
            trainingGuideLowARAdaptationEnabled: trainingGuideLowARAdaptationEnabled ?? current.trainingGuideLowARAdaptationEnabled,
            trainingGuideFallbackDomainName: trainingGuideFallbackDomainName ?? current.trainingGuideFallbackDomainName,
            trainingGuideFallbackSundaySelectedValue: trainingGuideFallbackSundaySelectedValue ?? current.trainingGuideFallbackSundaySelectedValue,
            originalResin20UseCount: originalResin20UseCount ?? current.originalResin20UseCount,
            originalResin40UseCount: originalResin40UseCount ?? current.originalResin40UseCount)
        Task { [weak self] in
            do { self?.autoDomainSettings = try await supervisor.saveAutoDomainSettings(next) }
            catch { self?.addLog(.error, "AutoDomain settings save failed: \(error.localizedDescription)") }
        }
    }

    func saveAutoArtifactSalvageSettings(
        javaScript: String? = nil, artifactSetFilter: String? = nil,
        maxArtifactStar: String? = nil, maxNumToCheck: Int? = nil,
        recognitionFailurePolicy: String? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor,
              let current = autoArtifactSalvageSettings else { return }
        let next = BetterGICoreAutoArtifactSalvageSettings(
            javaScript: javaScript ?? current.javaScript,
            artifactSetFilter: artifactSetFilter ?? current.artifactSetFilter,
            maxArtifactStar: maxArtifactStar ?? current.maxArtifactStar,
            maxArtifactStarOptions: current.maxArtifactStarOptions,
            maxNumToCheck: maxNumToCheck ?? current.maxNumToCheck,
            recognitionFailurePolicy:
                recognitionFailurePolicy ?? current.recognitionFailurePolicy,
            recognitionFailurePolicyOptions: current.recognitionFailurePolicyOptions)
        Task { [weak self] in
            do {
                self?.autoArtifactSalvageSettings =
                    try await supervisor.saveAutoArtifactSalvageSettings(next)
            } catch {
                self?.addLog(.error,
                    "AutoArtifactSalvage settings save failed: \(error.localizedDescription)")
            }
        }
    }

    func saveAutoFightSettings(
        strategyName: String? = nil, actionSchedulerByCd: String? = nil,
        fightFinishDetectEnabled: Bool? = nil, fastCheckEnabled: Bool? = nil,
        fastCheckParams: String? = nil, rotateFindEnemyEnabled: Bool? = nil,
        rotaryFactor: Int? = nil, checkBeforeBurst: Bool? = nil,
        isFirstCheck: Bool? = nil, checkEndDelay: String? = nil,
        beforeDetectDelay: String? = nil, guardianAvatar: String? = nil,
        guardianCombatSkip: Bool? = nil, burstEnabled: Bool? = nil,
        guardianAvatarHold: Bool? = nil, pickDropsAfterFightEnabled: Bool? = nil,
        pickDropsAfterFightSeconds: Int? = nil, kazuhaPickupEnabled: Bool? = nil,
        qinDoublePickUp: Bool? = nil, expBasedPickupEnabled: Bool? = nil,
        timeout: Int? = nil, swimmingEnabled: Bool? = nil
    ) {
        guard let supervisor = betterGICoreSupervisor, let current = autoFightSettings else { return }
        let next = BetterGICoreAutoFightSettings(
            strategyName: strategyName ?? current.strategyName,
            strategyOptions: current.strategyOptions,
            actionSchedulerByCd: actionSchedulerByCd ?? current.actionSchedulerByCd,
            fightFinishDetectEnabled:
                fightFinishDetectEnabled ?? current.fightFinishDetectEnabled,
            fastCheckEnabled: fastCheckEnabled ?? current.fastCheckEnabled,
            fastCheckParams: fastCheckParams ?? current.fastCheckParams,
            rotateFindEnemyEnabled: rotateFindEnemyEnabled ?? current.rotateFindEnemyEnabled,
            rotaryFactor: rotaryFactor ?? current.rotaryFactor,
            checkBeforeBurst: checkBeforeBurst ?? current.checkBeforeBurst,
            isFirstCheck: isFirstCheck ?? current.isFirstCheck,
            checkEndDelay: checkEndDelay ?? current.checkEndDelay,
            beforeDetectDelay: beforeDetectDelay ?? current.beforeDetectDelay,
            guardianAvatar: guardianAvatar ?? current.guardianAvatar,
            guardianAvatarOptions: current.guardianAvatarOptions,
            guardianCombatSkip: guardianCombatSkip ?? current.guardianCombatSkip,
            burstEnabled: burstEnabled ?? current.burstEnabled,
            guardianAvatarHold: guardianAvatarHold ?? current.guardianAvatarHold,
            pickDropsAfterFightEnabled:
                pickDropsAfterFightEnabled ?? current.pickDropsAfterFightEnabled,
            pickDropsAfterFightSeconds:
                pickDropsAfterFightSeconds ?? current.pickDropsAfterFightSeconds,
            kazuhaPickupEnabled: kazuhaPickupEnabled ?? current.kazuhaPickupEnabled,
            qinDoublePickUp: qinDoublePickUp ?? current.qinDoublePickUp,
            expBasedPickupEnabled: expBasedPickupEnabled ?? current.expBasedPickupEnabled,
            timeout: timeout ?? current.timeout,
            swimmingEnabled: swimmingEnabled ?? current.swimmingEnabled)
        Task { [weak self] in
            do { self?.autoFightSettings = try await supervisor.saveAutoFightSettings(next) }
            catch { self?.addLog(.error, "AutoFight settings save failed: \(error.localizedDescription)") }
        }
    }

    func toggleSoloTask(_ name: String, inputText: String? = nil) {
        guard let supervisor = betterGICoreSupervisor else { return }
        Task { [weak self] in
            guard let self else { return }
            do {
                if self.soloTaskStatus.name == name,
                   self.soloTaskStatus.state == "running",
                   let taskID = self.soloTaskStatus.taskID {
                    try await supervisor.stopSoloTask(taskID: taskID)
                } else {
                    self.soloTaskStatus = try await supervisor.startSoloTask(
                        name: name, inputText: inputText)
                }
                await self.pollSoloTaskStatus(supervisor)
            } catch {
                self.addLog(.error, "Core solo task \(name) failed: \(error.localizedDescription)")
            }
        }
    }

    private func pollSoloTaskStatus(_ supervisor: BetterGICoreProcessSupervisor) async {
        while true {
            do {
                soloTaskStatus = try await supervisor.soloTaskStatus()
            } catch {
                addLog(.error, "Core solo task status failed: \(error.localizedDescription)")
                return
            }
            guard soloTaskStatus.state == "running" || soloTaskStatus.state == "stopping" else {
                if let error = soloTaskStatus.error {
                    addLog(.error, "Core solo task failed: \(error)")
                }
                return
            }
            do {
                try await Task.sleep(for: .milliseconds(500))
            } catch {
                return
            }
        }
    }

    func refreshWindows() {
        guard !changingCloudTarget else { return }
        let windows = selectableWindows()
        if windows.isEmpty {
            if stopRuntimeIfGameProcessExited() {
                availableWindows = []
                selectedWindow = .unavailable(title: "Game process exited")
                gameWindowStatus = .missing
                return
            }
            availableWindows = []
            selectedWindow = .unavailable(title: "No game window selected")
            gameWindowStatus = .missing
            addLog(.warn, "Quartz window list contains no selectable game window")
            return
        }

        availableWindows = windows
        if runtimeLifecycle == .running, let targetPID = runtimeTargetProcessID {
            if let preserved = windows.first(where: {
                $0.id == selectedWindow.id && $0.ownerPID == targetPID
            }) {
                selectedWindow = preserved
            } else if !Self.isProcessAlive(targetPID) {
                gameWindowStatus = .missing
                stopRuntimeAfterGameExit()
                selectedWindow = .unavailable(title: "Game process exited")
                return
            } else if let replacement = QuartzWindowEnumerator.bestGameWindow(
                from: windows.filter { $0.ownerPID == targetPID })
            {
                selectedWindow = replacement
            } else {
                gameWindowStatus = .missing
                return
            }
        } else {
            let preserved = windows.first(where: { $0.id == selectedWindow.id })
            if manuallySelectedWindowID != nil, preserved == nil {
                manuallySelectedWindowID = nil
            }
            let best = QuartzWindowEnumerator.bestGameWindow(from: windows)
            if let preserved, preserved.id == manuallySelectedWindowID {
                selectedWindow = preserved
            } else if let best {
                if let preserved, preserved.isLikelyGameWindow,
                   preserved.gameWindowSelectionPriority >=
                    best.gameWindowSelectionPriority {
                    selectedWindow = preserved
                } else {
                    selectedWindow = best
                }
            } else if let preserved, preserved.isLikelyGameWindow {
                selectedWindow = preserved
            } else {
                selectedWindow = .unavailable(title: "No game window selected")
            }
        }

        gameWindowStatus = selectedWindow.isLikelyGameWindow
            || selectedWindow.id == manuallySelectedWindowID ? .detected : .missing
        let likelyCount = windows.filter(\.isLikelyGameWindow).count
        addLog(.debug, "Quartz window list refreshed — \(windows.count) windows, \(likelyCount) likely game windows")
        addLog(.info, "Selected game window: \(selectedWindow.displayName)")
        attemptAutoStartRuntime()
    }

    @discardableResult
    func refreshSelectedWindowGeometry() -> WindowInfo? {
        let windows = selectableWindows()
        if let refreshed = windows.first(where: { $0.id == selectedWindow.id }) {
            if refreshed != selectedWindow {
                selectedWindow = refreshed
            }
            if runtimeLifecycle == .running,
               runtimeGeometryPixelSize != refreshed.capturePixelSize {
                scheduleRuntimeGeometryRefresh(for: refreshed.capturePixelSize)
            }
            gameWindowStatus = refreshed.isLikelyGameWindow
                || refreshed.id == manuallySelectedWindowID ? .detected : .missing
            return refreshed
        }

        if runtimeLifecycle == .running, let targetPID = runtimeTargetProcessID {
            if !Self.isProcessAlive(targetPID) {
                availableWindows = windows
                gameWindowStatus = .missing
                stopRuntimeAfterGameExit()
                selectedWindow = .unavailable(title: "Game process exited")
                return nil
            }
            if let replacement = QuartzWindowEnumerator.bestGameWindow(
                from: windows.filter { $0.ownerPID == targetPID })
            {
                let previousWindowID = selectedWindow.isSynthetic ? nil : selectedWindow.id
                selectedWindow = replacement
                availableWindows = windows
                gameWindowStatus = .detected
                if runtimeGeometryPixelSize != replacement.capturePixelSize {
                    scheduleRuntimeGeometryRefresh(for: replacement.capturePixelSize)
                }
                if let previousWindowID {
                    addLog(.info,
                        "Game window recreated in the active process; rebound WindowID \(previousWindowID) to \(replacement.id).")
                }
                return replacement
            }
            availableWindows = windows
            gameWindowStatus = .missing
            return nil
        }

        if let replacement = QuartzWindowEnumerator.bestGameWindow(from: windows) {
            let previousWindowID = selectedWindow.isSynthetic ? nil : selectedWindow.id
            manuallySelectedWindowID = nil
            selectedWindow = replacement
            availableWindows = windows
            gameWindowStatus = .detected
            if runtimeLifecycle == .running,
               runtimeGeometryPixelSize != replacement.capturePixelSize {
                scheduleRuntimeGeometryRefresh(for: replacement.capturePixelSize)
            }
            if let previousWindowID {
                addLog(.info,
                    "Game window restarted; rebound WindowID \(previousWindowID) to \(replacement.id).")
            } else {
                addLog(.info, "Game window detected: \(replacement.displayName)")
            }
            return replacement
        }

        if !selectedWindow.isSynthetic {
            manuallySelectedWindowID = nil
            selectedWindow = .unavailable(title: "Game window unavailable")
            availableWindows = windows
            gameWindowStatus = .missing
            addLog(.warn, "Selected game window disappeared; waiting for a new Genshin window.")
        }
        return nil
    }

    func gameApplicationDidTerminate(processID: pid_t) {
        guard GameRuntimeLifecyclePolicy.shouldStopAfterTermination(
            runtimeLifecycle: runtimeLifecycle,
            targetProcessID: runtimeTargetProcessID,
            terminatedProcessID: processID
        ) else { return }
        gameWindowStatus = .missing
        stopRuntimeAfterGameExit()
        selectedWindow = .unavailable(title: "Game process exited")
    }

    private func stopRuntimeIfGameProcessExited() -> Bool {
        let targetProcessAlive = runtimeTargetProcessID.map(Self.isProcessAlive) ?? false
        guard GameRuntimeLifecyclePolicy.shouldStopWhenWindowUnavailable(
            runtimeLifecycle: runtimeLifecycle,
            targetProcessID: runtimeTargetProcessID,
            targetProcessAlive: targetProcessAlive
        ) else { return false }
        stopRuntimeAfterGameExit()
        return true
    }

    private func stopRuntimeAfterGameExit() {
        guard runtimeLifecycle == .running else { return }
        addLog(.info, "游戏已退出，BetterGI 自动停止截图器。")
        stopRuntime(
            completionMessage: "游戏已退出，运行时已自动停止。",
            completionLog: "Game process exited; BetterGI runtime stopped automatically.")
    }

    private static func isProcessAlive(_ processID: pid_t) -> Bool {
        guard processID > 0 else { return false }
        if Darwin.kill(processID, 0) == 0 {
            return true
        }
        return errno == EPERM
    }

    private func releaseAllRuntimeInputs() {
        guard !safetyGate.dryRun, safetyGate.realInputEnabled else { return }
        do {
            let report = try inputDispatcher.perform(
                .releaseAll,
                targetWindow: selectedWindow)
            addLog(
                .debug,
                "Released runtime inputs during shutdown: \(report.eventCount) events.")
        } catch {
            addLog(
                .error,
                "Failed to release runtime inputs during shutdown: \(error.localizedDescription)")
        }
    }

    private func scheduleRuntimeGeometryRefresh(for pixelSize: CGSize) {
        guard runtimeLifecycle == .running, betterGICoreSupervisor != nil,
              pendingRuntimeGeometryPixelSize != pixelSize else { return }
        pendingRuntimeGeometryPixelSize = pixelSize
        runtimeGeometryRefreshTask?.cancel()
        runtimeGeometryRefreshTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(250))
                guard let self, self.runtimeLifecycle == .running,
                      self.pendingRuntimeGeometryPixelSize == pixelSize,
                      let supervisor = self.betterGICoreSupervisor else { return }
                try await supervisor.refreshRuntimeGeometry()
                self.runtimeGeometryPixelSize = pixelSize
                self.pendingRuntimeGeometryPixelSize = nil
                self.addLog(.info,
                    "Game resolution changed to \(Int(pixelSize.width))x\(Int(pixelSize.height)); Core assets reloaded.")
            } catch is CancellationError {
                return
            } catch {
                guard let self, self.pendingRuntimeGeometryPixelSize == pixelSize else { return }
                self.pendingRuntimeGeometryPixelSize = nil
                self.addLog(.error,
                    "Core geometry refresh failed for \(Int(pixelSize.width))x\(Int(pixelSize.height)): \(error.localizedDescription)")
            }
        }
    }

    private func cancelRuntimeGeometryRefresh() {
        runtimeGeometryRefreshTask?.cancel()
        runtimeGeometryRefreshTask = nil
        pendingRuntimeGeometryPixelSize = nil
        runtimeGeometryPixelSize = nil
    }

    func setSelectedWindow(_ window: WindowInfo) {
        guard !runtimeLifecycle.isTransitioning else {
            addLog(.warn, "Cannot change the capture window while the runtime is transitioning.")
            return
        }
        guard window.id != 0, window.isOnScreen, !window.isSynthetic else {
            addLog(.warn, "Rejected an unavailable capture window: \(window.displayName)")
            return
        }
        if runtimeLifecycle == .running, window.id != selectedWindow.id {
            pendingRuntimeWindowSelection = window
            stopRuntime(
                completionMessage: "正在切换捕获窗口...",
                completionLog: "BetterGI runtime stopped before changing the capture window.")
            return
        }
        applySelectedWindow(window)
    }

    private func applySelectedWindow(_ window: WindowInfo) {
        let needsCloudSwitch = window.isHostedCloud != (inputDispatcher.deliveryMode == .webSdk)
        if needsCloudSwitch {
            guard !changingCloudTarget, !coreStartupInFlight else {
                addLog(.warn, "Core 正在切换或启动，请稍后选择云原神窗口。")
                return
            }
            changingCloudTarget = true
            runtimeLifecycle = .starting
            runtimeLifecycleMessage = "正在切换游戏宿主与输入会话..."
            Task { [weak self] in
                guard let self else { return }
                self.cloudWebHost?.bridge.suspend()
                self.corePlatformGeneration &+= 1
                await self.betterGICoreSupervisor?.stop()
                self.betterGICoreSupervisor = nil
                self.coreStatus = .missing
                self.inputDispatcher.shutdown()
                if window.isHostedCloud, let host = self.cloudWebHost {
                    self.inputDispatcher = CloudWebInputDispatcher(bridge: host.bridge, windowID: window.id)
                } else {
                    self.inputDispatcher = InputDispatcherFactory.make(selection: self.inputBackendSelection, launchArguments: self.launchArguments)
                }
                self.changingCloudTarget = false
                self.runtimeLifecycle = .stopped
                self.applySelectedWindow(window)
                if self.startAfterCloudSwitch && !self.pendingCloudClose {
                    self.startAfterCloudSwitch = false
                    self.startRuntime()
                }
                self.finishCloudClose()
            }
            return
        }
        manuallySelectedWindowID = window.id
        selectedWindow = window
        gameWindowStatus = .detected
        addLog(.info, "Window selected: \(window.displayName)")
        guard window.id != 0, window.isOnScreen, !window.isSynthetic, coreStatus != .ok else { return }
        coreStartupTask = Task { [weak self] in
            await self?.startBetterGICore()
        }
    }

    func selectWindow(byID id: CGWindowID) {
        guard let match = availableWindows.first(where: { $0.id == id }) else {
            addLog(.warn, "No window found for id \(id)")
            return
        }
        setSelectedWindow(match)
    }

    var isWindowValid: Bool {
        selectedWindow.id != 0 && selectedWindow.isOnScreen
    }

    func captureSelectedWindowOnce() {
        if selectedWindow.isSynthetic {
            captureStatus = .error
            addLog(.error, "Capture rejected: no real on-screen game window is selected")
            return
        }

        let targetWindow = selectedWindow
        captureStatus = .detected
        addLog(.info, "ScreenCaptureKit one-shot capture requested: \(targetWindow.displayName)")
        Task {
            do {
                let imageFrame = try await frameProvider.captureWindow(targetWindow)
                recordCapturedFrame(imageFrame)
                addLog(.info, "\(imageFrame.backendName) frame captured: \(imageFrame.metadata.sizeDescription) \(imageFrame.metadata.pixelFormatName)")
            } catch {
                captureStatus = .error
                addLog(.error, "ScreenCaptureKit capture failed: \(error.localizedDescription)")
            }
            if runtimeLifecycle != .running {
                await frameProvider.stopCapture()
            }
        }
    }

    private func recordInputAction(_ name: String, prefix: String) {
        let line = "[\(LogEntry.formatter.string(from: Date()))] \(prefix) \(name)"
        inputActionLog.insert(line, at: 0)
        if inputActionLog.count > 24 {
            inputActionLog.removeLast(inputActionLog.count - 24)
        }
        addLog(.debug, "Input action: \(name) [\(prefix)]")
    }

    /// Gate-checked dispatch — single entry point for platform input.
    /// Callers should NOT check the gate a second time.
    @discardableResult
    func dispatchInput(_ action: InputAction, source: ActionSource = .manual) -> InputSafetyGate.GateResult {
        switch prepareCoreInputDispatch(action, source: source) {
        case .immediate(let result):
            return result
        case .dispatch(let prepared):
            return completeCoreInputDispatch(
                prepared,
                result: Result { try prepared.perform() })
        }
    }

    func prepareCoreInputDispatch(
        _ action: InputAction,
        source: ActionSource = .runtimeTrigger
    ) -> CoreInputDispatchPreparation {
        let isReleaseAll = action == .releaseAll
        let requiresForegroundCheck =
            source == .runtimeTrigger
            && !safetyGate.dryRun
            && safetyGate.realInputEnabled
            && inputDispatcher.capabilities.requiresHostForeground

        let foregroundOK = requiresForegroundCheck
            ? isTargetWindowFrontmost(selectedWindow)
            : true

        let result = safetyGate.check(
            window: selectedWindow,
            isAppRunning: source == .runtimeTrigger
                ? runtimeLifecycle == .running || (isReleaseAll && runtimeLifecycle == .stopping)
                : appStatus == .running,
            source: source,
            allowRuntimeRealInput: allowRuntimeRealInput,
            isTargetFrontmost: foregroundOK
        )
        switch result {
        case .allow:
            return .dispatch(PreparedCoreInputDispatch(
                action: action,
                targetWindow: selectedWindow,
                dispatcher: inputDispatcher,
                deliveryMode: inputDispatcher.deliveryMode))
        case .dryRun:
            recordInputAction(action.displayName, prefix: "○")
        case .blocked:
            inputStatus = .error
            recordInputAction(action.displayName, prefix: "✕")
            addLog(.warn, "Input blocked: \(result.reason)")
        }
        return .immediate(result)
    }

    func completeCoreInputDispatch(
        _ prepared: PreparedCoreInputDispatch,
        result: Result<CGEventDispatchReport, Error>
    ) -> InputSafetyGate.GateResult {
        switch result {
        case .success(let report):
            inputStatus = .ok
            recordInputAction(prepared.action.displayName, prefix: "→")
            addLog(
                .debug,
                "Input dispatched: backend=\(prepared.deliveryMode.rawValue), "
                    + "targetPID=\(prepared.targetWindow.ownerPID), gate=passed, "
                    + "\(report.detail), events=\(report.eventCount)")
            return .allow
        case .failure(let error):
            inputStatus = .error
            recordInputAction(prepared.action.displayName, prefix: "✕")
            let reason =
                "Input dispatch failed: backend=\(prepared.deliveryMode.rawValue), "
                + "targetPID=\(prepared.targetWindow.ownerPID), "
                + error.localizedDescription
            addLog(.error, reason)
            return .blocked(reason: reason)
        }
    }

    func queryInput(_ query: InputQuery) throws -> Bool {
        let prepared = prepareCoreInputQuery(query)
        do {
            return try prepared.perform()
        } catch {
            throw completeCoreInputQuery(prepared, error: error)
        }
    }

    func prepareCoreInputQuery(_ query: InputQuery) -> PreparedCoreInputQuery {
        PreparedCoreInputQuery(
            query: query,
            targetWindow: selectedWindow,
            dispatcher: inputDispatcher,
            deliveryMode: inputDispatcher.deliveryMode)
    }

    func completeCoreInputQuery(
        _ prepared: PreparedCoreInputQuery,
        error: Error
    ) -> BetterGICorePlatformAdapterError {
            let reason =
                "Input query failed: backend=\(prepared.deliveryMode.rawValue), "
                + "targetPID=\(prepared.targetWindow.ownerPID), "
                + error.localizedDescription
            addLog(.error, reason)
            return BetterGICorePlatformAdapterError.inputRejected(reason)
    }

    func shutdownInputBackend() {
        musicGuidedKeyMonitor.stop()
        systemMetricsSamplingTask?.cancel()
        systemMetricsSamplingTask = nil
        inputDispatcher.shutdown()
    }

    private func startSystemMetricsSampling() {
        guard systemMetricsSamplingTask == nil else { return }
        let appProcessID = ProcessInfo.processInfo.processIdentifier
        systemMetricsSamplingTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                var processIDs = [appProcessID]
                if let supervisor = self.betterGICoreSupervisor,
                   let coreProcessID = await supervisor.processIdentifierForMetrics() {
                    processIDs.append(coreProcessID)
                }
                let snapshot = await self.systemMetricsSampler.sample(
                    bgiProcessIDs: processIDs)
                guard !Task.isCancelled else { return }
                self.systemMetrics = snapshot
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    return
                }
            }
        }
    }

    @discardableResult
    func dispatchGameAction(_ action: GIAction, type: GIKeyType = .keyPress, source: ActionSource = .manual) -> InputSafetyGate.GateResult {
        let key = keyBindings.key(for: action)
        guard let inputAction = keyBindings.inputAction(for: key, type: type) else {
            inputStatus = .error
            recordInputAction("\(action.displayName): \(key.displayName)", prefix: "✕")
            addLog(.error, "Input mapping unsupported: \(action.rawValue) -> \(key.rawValue)")
            return .blocked(reason: "Unsupported key binding: \(action.rawValue) -> \(key.rawValue)")
        }

        addLog(.debug, "Game action mapped: \(action.rawValue) -> \(key.displayName) [\(type.rawValue)]")
        return dispatchInput(inputAction, source: source)
    }

    func captureFrameForBetterGICore() async throws -> CaptureImageFrame {
        if selectedWindow.isHostedCloud {
            guard let host = cloudWebHost, host.verifyReady(), let info = host.windowInfo(), info.contentRectOverride != nil else { throw CloudWebInputError.unavailable }
            selectedWindow = info
        }
        let targetWindow = selectedWindow
        guard targetWindow.id != 0, targetWindow.isOnScreen, !targetWindow.isSynthetic else {
            throw BetterGICoreRPCError.protocolViolation("No real on-screen game window is selected for Core capture.")
        }
        let imageFrame = try await frameProvider.captureWindow(targetWindow)
        if targetWindow.isHostedCloud {
            guard selectedWindow.id == targetWindow.id, let host = cloudWebHost, host.verifyReady(),
                  let current = host.windowInfo(), CloudGameGeometry.matchesCapture(current, targetWindow) else {
                throw CloudWebInputError.unavailable
            }
        }
        recordCapturedFrame(imageFrame)
        return imageFrame
    }

    private func recordCapturedFrame(_ imageFrame: CaptureImageFrame) {
        latestFrameStore.update(imageFrame)
        lastCaptureImageFrame = imageFrame
        lastCapturedFrame = imageFrame.metadata
        let now = Date()
        captureTimestamps.append(now)
        captureTimestamps.removeAll { now.timeIntervalSince($0) > 2 }
        if let first = captureTimestamps.first, captureTimestamps.count > 1 {
            let duration = now.timeIntervalSince(first)
            measuredCaptureFPS = duration > 0
                ? Int(((Double(captureTimestamps.count - 1) / duration).rounded()))
                : 0
        } else {
            measuredCaptureFPS = 0
        }
        captureStatus = .ok
    }

    var betterGICoreRunURL: URL {
        runtimeResourceStore.rootURL.appendingPathComponent("Run", isDirectory: true)
    }

    func resetUIState() {
        Task { await frameProvider.stopCapture() }
        schedulerExecutionTask?.cancel()
        schedulerExecutionTask = nil
        cancelRuntimeGeometryRefresh()
        appStatus = .idle
        runtimeLifecycle = .stopped
        gameWindowStatus = .missing
        captureStatus = .missing
        inputStatus = .missing
        coreStatus = .error
        debugConfidence = 0.86
        selectedWindow = .unavailable()
        availableWindows = []
        lastCapturedFrame = nil
        lastCaptureImageFrame = nil
        captureTimestamps = []
        measuredCaptureFPS = 0
        runtimeTargetProcessID = nil
        pendingRuntimeWindowSelection = nil
        schedulerExecutionStatus = "Idle"
        currentSchedulerProjectID = nil
        safetyGate.resetCounters()
        addLog(.info, "UI state reset")
    }
}
