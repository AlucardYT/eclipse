pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// camada Eclipse — gerado por ferramentas/gerar-config-ii.py, não edite à mão.
// A árvore de opções do ii (só os padrões) para os widgets portados; as mudanças ficam em
// ~/.config/eclipse/widgets-ii.json.
Singleton {
    id: root

    readonly property alias options: adaptador
    property bool ready: false

    function removeWidgetFromDesktop(widgetId: string): void {
        Widgets.removerTipo(widgetId);
    }

    function updateWidgetImagePath(instanceId: string, path: string): void {
        Widgets.definirOpcao(instanceId, "imagePath", path);
    }

    Timer {
        id: gravarConfig

        interval: 300
        onTriggered: arquivoConfig.writeAdapter()
    }

    FileView {
        id: arquivoConfig

        path: `${Quickshell.env("HOME")}/.config/eclipse/widgets-ii.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.ready = true
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
            root.ready = true;
        }
        onAdapterUpdated: gravarConfig.restart() // gravar na hora perdia atribuições seguidas (ver Persistent.qml)

            JsonAdapter {
            id: adaptador
                property int configVersion: 0
                property string panelFamily: "ii"
                property JsonObject tablet: JsonObject {
                    property int homeWorkspace: 0
                    property JsonObject dock: JsonObject {
                        property bool reserveSpace: true
                        property int height: 96
                        property int iconSize: 48
                        property bool showAppRow: true
                        property bool autoHideOnOccupiedWorkspace: false
                        property bool keepNavigationVisible: true
                        property bool showNavigation: true
                        property list<string> navigationOrder: ["back", "home", "recents"]
                        property bool showRunningApps: true
                        property int maximumRecents: 0
                        property bool showAppDrawerButton: true
                        property bool showSearchBar: true
                        property int searchBarWidth: 320
                        property string searchBarStyle: "extended"
                        property string searchLeadingAction: "search"
                        property string searchTrailingAction: "apps"
                        property string searchPlaceholder: ""
                        property bool showAppDividers: true
                        property bool showWorkspaceArrows: true
                        property bool showPageCounter: true
                        property bool hidePageCounterOnOccupiedWorkspace: true
                        property bool compactWhenPageCounterHidden: true
                        property string backgroundStyle: "none"
                        property bool backgroundFloating: false
                        property int backgroundOpacity: 75
                        property string appTapAction: "focus"
                        property int doubleTapLaunchMs: 320
                    }
                    property JsonObject recents: JsonObject {
                        property string layout: "list"
                        property int gridColumns: 2
                        property int gridRows: 2
                        property bool showCardActions: true
                        property int backdropOpacity: 82
                    }
                    property JsonObject navigation: JsonObject {
                        property bool sendBackKeyToApps: true
                        property string backKey: "alt_left"
                        property string customBackMods: ""
                        property string customBackKey: ""
                    }
                    property JsonObject windows: JsonObject {
                        property string floatMode: "off"
                        property int floatWidthPercent: 62
                        property int floatHeightPercent: 68
                        property bool cascade: true
                        property list<string> exclusions: ["quickshell"]
                        property bool touchControls: true
                        property int touchControlsHeight: 40
                        property bool splitHandles: true
                        property int splitHandleWidth: 12
                        property int splitHandleSpacing: 4
                    }
                    property JsonObject bubble: JsonObject {
                        property bool enable: true
                        property bool showOverFullscreen: true
                        property int size: 56
                        property int idleOpacity: 65
                        property int idleAfterSeconds: 4
                        property bool snapToEdge: true
                        property list<string> actions: [
                        // Live draw leads: it is marked prominent in the registry, so it
                        // is the wide bar at the top of the sheet rather than one square
                        // among eight. A pen comes out mid-thought and the control for it
                        // has to be the one that cannot be missed.
                        "liveDraw", "osk", "toggleFloating", "toggleFullscreen", "regionScreenshot", "sidebarRight", "recents", "appDrawer"]
                    }
                    property JsonObject pen: JsonObject {
                        property bool enable: false
                        property bool cursor: true
                        property string cursorTheme: ""
                        property int cursorSize: 20
                        property list<string> buttons: ["dragWindow", "back"]
                    }
                    property JsonObject liveDraw: JsonObject {
                        property bool enable: true
                        property int width: 4
                        property bool pressure: true
                        property int smoothing: 55
                        property list<string> palette: ["#ffffff", "#111111", "#e53935", "#fb8c00", "#fdd835", "#43a047", "#1e88e5", "#8e24aa"]
                        property bool workspaceParallax: true
                    }
                    property JsonObject hubMode: JsonObject {
                        property bool enable: false
                        property bool requireCharging: true
                        property int idleSeconds: 120
                        property bool pauseWhilePlaying: true
                    }
                    property JsonObject gestures: JsonObject {
                        property string sideEdges: "back"
                        property string bottomEdge: "android"
                    }
                    property JsonObject appDrawer: JsonObject {
                        property string sortMode: "name"
                        property int edgeDragHeight: 8
                        property bool showSortButton: true
                        property bool showCategoryFilter: true
                        property bool showWorkspacesOverview: false
                        property bool longPressMenu: true
                        property bool dragToLaunch: true
                        property int edgeSwitchDelay: 600
                        property bool showSuggestions: true
                        property bool showToolShelf: true
                        property bool showClipboardResults: true
                        property bool showFileResults: true
                        property bool searchWholeSystem: true
                        property bool showQuickToggleResults: true
                        property int sideResultLimit: 6
                        property int tileWidth: 0
                        property int iconSize: 0
                    }
                }
                property JsonObject policies: JsonObject {
                    property int ai: 1
                    property int weeb: 0
                    property int wallpapers: 0
                    property int translator: 1
                    property int player: 0
                    property int phone: 1
                    property int anki: 0
                }
                property JsonObject phone: JsonObject {
                    property string service: ""
                    property bool kdeconnectEnabled: true
                    property bool remoteCommands: true
                    property bool mirrorNotificationsToDesktop: true
                    property bool showPeripheralCards: true
                    property JsonObject contacts: JsonObject {
                        property bool enabled: true
                        property list<string> favoriteIds: []
                        property bool showAvatars: true
                        property string sortBy: "first"
                        property bool hideUnnamed: true
                    }
                    property JsonObject scrcpy: JsonObject {
                        property bool stayAwake: false
                        property bool turnScreenOff: false
                        property bool noPowerOn: false
                        property bool noAudio: false
                        property bool showTouches: false
                        property bool fullscreen: false
                        property bool alwaysOnTop: false
                        property int maxFps: 0
                        property string bitRate: "20M"
                        property int maxSize: 0
                        property int videoBuffer: 0
                        property bool useWireless: false
                        property bool autoWirelessIp: true
                        property bool pinAdbPort: false
                        property bool autoResume: true
                        property JsonObject wireless: JsonObject {
                            property bool limit: true
                            property int maxFps: 60
                            property string bitRate: "14M"
                            property int maxSize: 0
                            property string codec: "auto"
                        }
                        property string wirelessIp: ""
                        property string wirelessPort: "5555"
                        property bool showTerminal: false
                        property string keyboardMode: "uhid"
                        property bool clipboardSync: true
                        property JsonObject recording: JsonObject {
                            property string folder: ""
                            property bool withAudio: true
                            property string bitRate: "24M"
                            property int maxFps: 60
                        }
                        property JsonObject embed: JsonObject {
                            property bool enabled: true
                            property int keepWarmSeconds: 120
                        }
                        property JsonObject appMode: JsonObject {
                            property bool enabled: true
                            property bool showAppIcons: true
                            property string iconShape: "oneui"
                            property bool flexDisplay: true
                            property string onSessionEnd: "home"
                            property bool autoUnlock: true
                            property int displayWidth: 1280
                            property int displayHeight: 960
                            property int density: 160
                            property bool keepActive: true
                            property bool systemDecorations: true
                            property list<string> favoritePackages: []
                        }
                    }
                    property JsonObject webcam: JsonObject {
                        property bool enabled: false
                        property string cameraFacing: "front"
                        property string resolution: "1280x720"
                        property int fps: 30
                        property string bitrate: "4M"
                        property bool mirrorHorizontally: false
                        property int rotateDegrees: 0
                        property string connection: "wifi"
                        property string wifiIp: ""
                        property int port: 4747
                    }
                    property JsonObject microphone: JsonObject {
                        property bool enabled: false
                        property string connection: "wifi"
                        property string wifiIp: ""
                        property int port: 4748
                        property bool noiseSuppression: false
                        property bool echoCancellation: false
                        property bool autoGainControl: false
                        property int micGain: 100
                        property bool setAsDefault: false
                    }
                }
                property JsonObject iiTools: JsonObject {
                    property bool enable: true
                    property bool primary: true
                    property int port: 47210
                    property JsonObject remote: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject audio: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject media: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject perf: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject wol: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject dnd: JsonObject {
                        property bool enable: true
                        property bool phoneFollowsShell: true
                        property list<string> modes: []
                        property bool shellFollowsPhone: true
                        property string phoneTurnsOn: ""
                    }
                    property JsonObject pcLive: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject pcMedia: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject handoff: JsonObject {
                        property bool onLock: true
                    }
                    property JsonObject wallSync: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject look: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject files: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject gallery: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject touchpad: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject draw: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject present: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject screen: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject camera: JsonObject {
                        property bool enable: true
                        property bool useDroidcam: false
                        property string output: "auto"
                    }
                    property JsonObject mic: JsonObject {
                        property bool enable: true
                        property bool useDroidcam: false
                    }
                    property JsonObject callAudio: JsonObject {
                        property bool enable: true
                        property bool auto: true
                    }
                    property JsonObject phoneData: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject screenshots: JsonObject {
                        property bool enable: true
                        property bool autoToPhone: true
                    }
                    property JsonObject clipboard: JsonObject {
                        property bool enable: true
                        property bool history: true
                    }
                    property JsonObject share: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject notifications: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject otp: JsonObject {
                        property bool enable: true
                        property bool autoCopy: true
                        property int clearAfter: 60
                    }
                    property JsonObject calls: JsonObject {
                        property bool enable: true
                        property bool pauseMedia: true
                    }
                    property JsonObject wallpaper: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject deck: JsonObject {
                        property bool enable: true
                        property list<var> commands: []
                    }
                    property JsonObject liveUpdates: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject usage: JsonObject {
                        property bool enable: true
                    }
                }
                property JsonObject localsend: JsonObject {
                    property bool autoStart: true
                    property string downloadPath: ""
                    property bool showNotifications: true
                    property bool preferPopupOverNotification: true
                }
                property JsonObject googleDrive: JsonObject {
                    property bool enabled: false
                    property string syncInterval: "3d"
                    property bool syncOnBoot: true
                    property bool syncOnNetworkChange: false
                    property int bandwidthLimitKbps: 0
                    property bool pauseOnMeteredConnection: true
                    property list<string> backupFolders: []
                    property list<string> excludePatterns: ["*.tmp", "*.swp", "*.lock", "node_modules/", ".git/", "__pycache__/"]
                    property string driveBasePath: ""
                    property bool notifyOnComplete: true
                    property bool notifyOnError: true
                    property int keepVersions: 3
                    property bool deleteRemoteOrphans: false
                    property bool onlyModifiedSinceLastSync: false
                    property string lastSyncTime: ""
                    property string lastSyncStatus: ""
                    property int lastSyncFileCount: 0
                    property real lastSyncSizeMb: 0.0
                    property list<var> syncHistory: []
                    property real totalDriveUsageMb: 0.0
                    property real driveQuotaMb: 0.0
                    property real driveBackupUsageMb: 0.0
                }
                property JsonObject todo: JsonObject {
                    property string provider: "local"
                    property int refreshIntervalMinutes: 5
                    property JsonObject googleTasks: JsonObject {
                        property string taskListId: ""
                        property string taskListTitle: ""
                    }
                }
                property JsonObject vpn: JsonObject {
                    property bool enabled: false
                    property bool autoConnect: false
                    property string backend: "networkmanager"
                    property string defaultProfile: ""
                    property string defaultProvider: "networkmanager"
                    property string recentProvider: "networkmanager"
                    property string defaultLocation: ""
                    property bool protonSecureCore: false
                    property bool disconnectOnDisable: false
                    property bool killSwitch: false
                    property bool blockLan: false
                    property bool enableDiagnostics: true
                }
                property JsonObject tailscale: JsonObject {
                    property bool enabled: false
                    property bool autoConnect: false
                    property bool acceptDns: true
                    property bool shieldsUp: false
                    property bool ssh: false
                    property string exitNode: ""
                    property list<string> advertiseRoutes: []
                    property bool advertiseExitNode: false
                    property bool showPeers: true
                    property bool stopDaemonWhenDisabled: false
                    property bool enableDiagnostics: true
                }
                property JsonObject dnsOverTls: JsonObject {
                    property bool enabled: false
                    property string preset: "adguard"
                    property string serverName: "dns.adguard-dns.com"
                    property string serverAddress: "94.140.14.14"
                    property string fallbackAddress: "94.140.15.15"
                    property bool strict: true
                    property bool routeAllQueries: true
                    property bool reapplyOnNetworkChange: true
                }
                property JsonObject screenShader: JsonObject {
                    property string lastUsed: ""
                    property list<string> extraShaderDirs: []
                }
                property JsonObject ai: JsonObject {
                    property bool indexAtStartup: true
                    property bool autoTitle: true
                    property bool ephemeralInterfaceMessages: false
                    property string systemPrompt: "## Style\n- Use casual tone, don't be formal!\n- Always be brief and to the point, unless asked otherwise\n- Don't repeat the user's question\n- Be approachable: Avoid using overly complicated, domain-specific terms and provide analogies when asked to explain a concept\n\n## Context (ignore when irrelevant)\n- You are a helpful and inspiring sidebar assistant on a {DISTRO} Linux system\n- Desktop environment: {DE}\n- Current date & time: {DATETIME}\n- Focused app: {WINDOWCLASS}\n\n## Presentation\n- Use Markdown features in your response: \n  - **Bold** text to **highlight keywords** in your response\n  - **Split long information into small sections** with h2 headers and a relevant emoji at the start of it (for example `## \ud83d\udc27 Linux`). Bullet points are preferred over long paragraphs, unless you're offering writing support or instructed otherwise by the user.\n- Asked to compare different options? You should firstly use a table to compare the main aspects, then elaborate or include relevant comments from online forums *after* the table. Make sure to provide a final recommendation for the user's use case!\n- Use LaTeX formatting for mathematical and scientific notations whenever appropriate. Enclose all LaTeX '$$' delimiters. NEVER generate LaTeX code in a latex block unless the user explicitly asks for it. DO NOT use LaTeX for regular documents (resumes, letters, essays, CVs, etc.).\n\nThanks!\n"
                    property JsonObject tools: JsonObject {
                        property string mode: "functions"
                        property bool localModels: false
                        property list<string> alwaysAllow: ["settings_search", "settings_get", "switch_to_search_mode", "web_search", "fetch_url"]
                        property list<string> alwaysDeny: []
                        property bool reviewConfigChanges: true
                        property bool scopePerConversation: false
                        property int logSize: 50
                        property bool allowShellInLocalPolicy: false
                    }
                    property int maxOutputTokens: 0
                    property bool showTokensPerSecond: false
                    property bool showOpenRouterSessionCost: false
                    property int connectTimeout: 15
                    property int requestTimeout: 300
                    property int maxRetries: 2
                    property int maxAttachmentMib: 8
                    property int maxAttachments: 6
                    property JsonObject context: JsonObject {
                        property bool manage: true
                        property bool summarise: true
                        property int reserveTokens: 4096
                    }
                    property bool extractDocuments: true
                    property JsonObject files: JsonObject {
                        property list<string> roots: []
                    }
                    property JsonObject vision: JsonObject {
                        property bool ocrEnabled: true
                    }
                    property JsonObject voice: JsonObject {
                        property bool enabled: false
                    }
                    property JsonObject rag: JsonObject {
                        property bool enabled: false
                        property string embeddingModel: ""
                        property list<var> collections: []
                    }
                    property JsonObject notify: JsonObject {
                        property bool whenDone: true
                        property bool onlyWhenAway: true
                        property int minimumSeconds: 4
                    }
                    property JsonObject memory: JsonObject {
                        property bool enabled: true
                        property int limit: 40
                    }
                    property JsonObject sessions: JsonObject {
                        property int retentionDays: 30
                    }
                    property list<var> projects: []
                    property list<var> personas: []
                    property list<var> customModels: []
                }
                property JsonObject appearance: JsonObject {
                    property bool extraBackgroundTint: true
                    property int fakeScreenRounding: 1
                    property int wrappedFrameThickness: 6
                    property bool sharpMode: false
                    property string globalRounding: "large"
                    property int roundingValue: 28
                    property int defaultBorderRadius: 18
                    property bool toggleWindowRounding: true
                    property real iconTintPercentage: 0.6
                    property JsonObject fonts: JsonObject {
                        property bool enableCustom: false
                        property string main: "Google Sans Flex"
                        property string numbers: "Google Sans Flex"
                        property string title: "Google Sans Flex"
                        property string iconNerd: "JetBrainsMono Nerd Font"
                        property string monospace: "JetBrainsMono Nerd Font"
                        property string reading: "Readex Pro"
                        property string expressive: "Space Grotesk"
                        property bool roundnessFull: true
                    }
                    property JsonObject transparency: JsonObject {
                        property bool enable: false
                        property bool automatic: false
                        property bool popups: false
                        property real backgroundTransparency: 0.48
                        property real contentTransparency: 0.38
                    }
                    property int blurSize: 10
                    property JsonObject blur: JsonObject {
                        property string mode: "live"
                        property bool opaqueWindows: false
                        property bool appWindows: true
                        property bool advancedOptions: false
                        property int passes: 3
                        property real noise: 0.05
                        property real contrast: 0.89
                        property real brightness: 1.0
                        property real vibrancy: 0.2
                        property real vibrancyDarkness: 0.2
                        property bool ignoreOpacity: true
                        property bool newOptimizations: true
                        property bool xray: false
                        property bool special: false
                        property bool popups: false
                        property real popupsIgnoreAlpha: 0.6
                        property bool inputMethods: true
                        property real inputMethodsIgnoreAlpha: 0.8
                    }
                    property int borderWidth: 1
                    property int gapsIn: 4
                    property int gapsOut: 5
                    property real ignoreAlpha: 0.5
                    property JsonObject wallpaperTheming: JsonObject {
                        property bool enableAppsAndShell: true
                        property bool enableQtApps: true
                        property bool enableTerminal: true
                        property bool autoRestartQuickshell: false
                        property JsonObject terminalGenerationProps: JsonObject {
                            property real harmony: 0.6
                            property real harmonizeThreshold: 100
                            property real termFgBoost: 0.35
                            property bool forceDarkMode: false
                        }
                    }
                    property JsonObject icons: JsonObject {
                        property bool enableThemed: false
                        property bool enableShapeMask: false
                        property string shapeMask: "Circle"
                        property JsonObject iiPack: JsonObject {
                            property string shape: "circle"
                            property real plateScale: 1.0
                            property real glyphScale: 1.0
                            property string source: ""
                        }
                    }
                    property string borderColorType: "primary"
                    property bool borderless: true
                    property string iconTheme: "Papirus"
                    property JsonObject palette: JsonObject {
                        property string type: "scheme-intense"
                        property string accentColor: ""
                        property JsonObject overrides: JsonObject {
                            property JsonObject dark: JsonObject {
                                property string primary: ""
                                property string secondary: ""
                                property string tertiary: ""
                                property string surface: ""
                            }
                            property JsonObject light: JsonObject {
                                property string primary: ""
                                property string secondary: ""
                                property string tertiary: ""
                                property string surface: ""
                            }
                        }
                    }
                    property list<string> customColorSchemes: []
                    property real animationMultiplier: 0.8000000000000001
                    property bool colorfulScrollbar: false
                    property bool scrollAnimations: false
                    property bool scrollFadeMask: false
                    property bool settingsPerformanceMode: true
                    property int settingsUnloadDelay: 0
                    property JsonObject appLaunchAnimation: JsonObject {
                        property bool enable: true
                        property string style: "scale"
                        property string slideDirection: "auto"
                        property int startPercent: 20
                        property real speed: 4.0
                        property string curve: "iiAppOpen"
                    }
                    property JsonObject openrgb: JsonObject {
                        property bool enable: false
                        property bool applyOnStartup: true
                        property real fadeDuration: 0.5
                        property real interpolationSteps: 100
                        property list<var> devices: []
                    }
                }
                property JsonObject audio: JsonObject {
                    property JsonObject protection: JsonObject {
                        property bool enable: false
                        property real maxAllowedIncrease: 10
                        property real maxAllowed: 99
                    }
                }
                property JsonObject apps: JsonObject {
                    property string bluetooth: "kcmshell6 kcm_bluetooth"
                    property string changePassword: "kitty -1 --hold=yes fish -i -c 'passwd'"
                    property string editor: "zeditor"
                    property string network: "kcmshell6 kcm_networkmanagement"
                    property string manageUser: "kcmshell6 kcm_users"
                    property string networkEthernet: "kcmshell6 kcm_networkmanagement"
                    property string taskManager: "plasma-systemmonitor --page-name Processes"
                    property string terminal: "kitty -1"
                    property string update: "kitty -1 --hold=yes fish -i -c 'pkexec pacman -Syu'"
                    property string volumeMixer: ""
                }
                property JsonObject appStats: JsonObject {
                    property bool enable: false
                    property int sampleIntervalMs: 10000
                    property int flushIntervalMs: 60000
                    property int retentionDays: 31
                    property string retentionMode: "previousMonth"
                    property string energySource: "auto"
                    property int gpuFullEvery: 30
                    property bool trackNetwork: true
                    property int idleTimeoutSec: 300
                    property bool trackHeadless: true
                    property bool showHeadless: false
                    property bool overlayEnabled: true
                    property string defaultGranularity: "day"
                    property string defaultMetric: "fg"
                    property bool rememberLastView: true
                    property string lastGranularity: "day"
                    property string lastMetric: "fg"
                    property string lastView: "apps"
                    property bool weekStartsMonday: true
                    property bool keepSelection: false
                    property bool showComparison: false
                    property int minDurationSec: 0
                    property string sourceFilter: "all"
                }
                property JsonObject screenTime: JsonObject {
                    property bool enable: true
                    property list<var> limits: []
                    property list<var> schedules: []
                    property list<string> alwaysAllowed: []
                    property int warnMinutes: 5
                    property bool warnLastMinute: true
                    property bool notifyOnLimit: true
                    property int overdueReminderMinutes: 15
                    property int autoCloseSeconds: 0
                    property string pinHash: ""
                    property bool pinForEdits: false
                }
                property JsonObject modes: JsonObject {
                    property bool enable: false
                    property bool overlayEnabled: true
                    property bool presetsSeeded: false
                    property string flash: "auto"
                    property bool lockPill: true
                    property string lastTab: "modes"
                    property string lastModeId: ""
                    property string lastRoutineId: ""
                    property int graceSec: 5
                    property list<var> modes: []
                    property list<var> routines: []
                    property JsonObject game: JsonObject {
                        property bool useLauncherClasses: true
                        property bool useDesktopCategory: true
                        property bool useGpuHeuristic: true
                        property bool useMangoHudLog: false
                        property int gpuThreshold: 45
                        property int holdSec: 20
                        property list<string> extraClasses: []
                        property list<string> ignoreClasses: []
                    }
                }
                property list<var> bluetoothDeviceImages: []
                property JsonObject bluetooth: JsonObject {
                    property JsonObject budsLink: JsonObject {
                        property bool enabled: false
                        property bool preferBudsLink: true
                        property bool showIntegrationNotices: true
                        property bool showBatteryBreakdown: true
                        property bool showControlsInBarPopup: true
                        property bool showControlsInConnectionPopup: true
                        property bool showEnhancedSettingsCard: true
                    }
                }
                property JsonObject background: JsonObject {
                    property bool enable: true
                    property bool blurGradientExperiment: false
                    property JsonObject referenceResolution: JsonObject {
                        property int width: 1920
                        property int height: 1080
                    }
                    property JsonObject widgets: JsonObject {
                        property int gridStep: 10
                        property string colorScheme: "default"
                        property bool tintOpacityEnabled: false
                        property real tintOpacity: 0.55
                        property bool lightweightPreviews: true
                        property bool showOnlyOnSingleMonitor: false
                        property string targetMonitor: ""
                        property JsonObject clock_cookie: JsonObject {
                            property bool enable: false
                            property bool disableAnimationOnLock: false
                            property string placementStrategy: "free"
                            property real x: 1518.98
                            property real y: 168.8
                            property bool aiStyling: false
                            property string aiStylingModel: "gemini"
                            property int sides: 14
                            property string backgroundStyle: "cookie"
                            property string backgroundShape: "Arch"
                            property string dialNumberStyle: "full"
                            property string hourHandStyle: "fill"
                            property string minuteHandStyle: "medium"
                            property string secondHandStyle: "dot"
                            property string dateStyle: "bubble"
                            property bool timeIndicators: true
                            property bool hourMarks: false
                            property bool dateInClock: true
                            property bool constantlyRotate: false
                            property bool quoteEnable: false
                            property string quoteText: ""
                        }
                        property JsonObject clock_expressive_card: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject clock_flex: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool useAltColors: true
                        }
                        property JsonObject clock_digital: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool adaptiveAlignment: true
                            property bool showDate: true
                            property bool animateChange: true
                            property bool vertical: false
                            property real lineSpacing: 0
                            property bool colorful: false
                            property bool showColon: true
                            property JsonObject font: JsonObject {
                                property real weight: 350
                                property real width: 100
                                property real size: 90
                                property real roundness: 0
                            }
                            property bool quoteEnable: false
                            property string quoteText: ""
                        }
                        property JsonObject clock_nagasaki: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool monochrome: false
                        }
                        property JsonObject clock_word: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int size: 240
                            property string backgroundStyle: "shape"
                            property string backgroundShape: "Circle"
                        }
                        property JsonObject clock_dial: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool showTicks: true
                            property bool showMinuteHand: true
                            property bool enableShadows: false
                            property bool enableInnerShadow: false
                            property string hourHandStyle: "fill"
                            property string minuteHandStyle: "medium"
                            property bool showSecondHand: false
                            property string secondHandStyle: "dot"
                            property bool showNumberRing: false
                            property bool expressiveColors: false
                        }
                        property JsonObject nagasaki_text: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int size: 200
                        }
                        property JsonObject clock_hori: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool useAltColors: false
                        }
                        property JsonObject clock_ios: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool showDate: true
                            property real dateSpacing: -8
                            property string clockFontVariant: "bold"
                            property string dateFontVariant: "medium"
                        }
                        property JsonObject clock_ios_tile: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showTicks: true
                        }
                        property JsonObject clock_ios_analog: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showSeconds: true
                            property bool showDial: true
                        }
                        property JsonObject clock_california: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showSeconds: true
                            property bool showDate: true
                        }
                        property JsonObject clock_nothing: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool use24h: true
                            property bool showAmPmChip: true
                            property bool showTopLabel: true
                            property bool showDate: true
                            property bool useAccentColor: false
                        }
                        property JsonObject nothing_wheel_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject media: JsonObject {
                            property bool enable: true
                            property string style: "circular"
                            property string placementStrategy: "free"
                            property real x: 249.21
                            property real y: 612.92
                            property bool useAlbumColors: true
                            property bool hideAllButtons: false
                            property bool showPreviousToggle: true
                            property bool tintArtCover: false
                            property string backgroundShape: "Cookie12Sided"
                            property bool rotateAlbumArt: true
                            property bool showTimeInfo: true
                            property bool showArtist: true
                            property bool showProgressSlider: true
                            property bool dynamicAlbumColors: false
                            property JsonObject glow: JsonObject {
                                property bool enable: true
                                property real brightness: 10
                            }
                            property JsonObject visualizer: JsonObject {
                                property bool enable: false
                                property real opacity: 0.15
                                property int smoothing: 2
                                property int blur: 1
                            }
                        }
                        property JsonObject circular_media: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 249.21
                            property real y: 612.92
                            property bool useAlbumColors: true
                            property bool enableGlassReflection: true
                            property bool enableShadows: false
                            property bool showPrevButton: true
                            property bool showNextButton: true
                            property bool showDevicePill: true
                            property string progressShape: "Cookie9Sided"
                            property int widgetSize: 100
                        }
                        property JsonObject wearos_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property bool useAlbumColors: true
                            property bool enableGlassReflection: true
                            property bool showDistroLogo: true
                            property bool showSunsetComplication: true
                            property bool showDigitalTimePill: true
                            property bool showBatteryPill: true
                            property bool showHourSubDial: true
                            property bool showBedtimeIcon: true
                            property bool showKdeConnect: true
                            property bool showDateComplication: true
                            property bool showMinuteHand: true
                            property bool showOuterNumbers: true
                            property bool showInnerNumbers: true
                            property bool showBezelRing: true
                            property bool enableShadows: false
                            property int widgetSize: 100
                        }
                        property JsonObject wearos_arc_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property bool blackBackground: false
                            property bool enableGlassReflection: true
                            property bool enableBackgroundPattern: true
                            property string leftComplication: "weather"
                            property string rightComplication: "battery"
                            property string bottomComplication: "calendar"
                            property bool enableShadows: false
                        }
                        property JsonObject concentric_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string dialStyle: "concentric"
                            property string frameStyle: "none"
                            property bool boldFont: false
                            property bool use24h: true
                            property bool showHourText: true
                            property string hourHandStyle: "hide"
                            property string minuteHandStyle: "hide"
                            property string secondHandStyle: "hide"
                            property bool showHourMarks: false
                            property string minuteStyle: "pill_horizontal"
                            property bool showArc24h: false
                            property bool showHourSubDial: false
                            property bool showSunsetDial: false
                            property string bottomSubDialContent: "weather_temp"
                            property bool showMinuteDot: false
                            property bool quoteEnable: false
                            property string quoteText: ""
                            property int minutePillLeftMargin: 67
                            property int subdialMarginOffset: 5
                            property int dialMarginOffset: 3
                            property int hourPixelSize: 30
                            property int hourFontWeight: 600
                            property int hourFontWidth: 85
                            property int hourFontRound: 100
                            property bool useBlackBg: false
                            property bool enableGlassReflection: false
                            property bool enableShadows: false
                        }
                        property JsonObject month_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property bool showMonthRing: true
                            property bool showDayRing: true
                            property bool showWeekRing: true
                            property bool showMonthPill: true
                            property bool showDayPill: true
                            property bool showWeekPill: true
                            property bool showTickMarks: true
                            property bool boldFont: true
                            property bool useBlackBg: true
                            property bool enableGlassReflection: false
                            property string hourHandStyle: "fill"
                            property string minuteHandStyle: "medium"
                            property string secondHandStyle: "line"
                        }
                        property JsonObject scallop_dot_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property bool boldFont: true
                            property bool useBlackBg: false
                            property bool enableGlassReflection: false
                            property bool showHourHand: true
                            property bool showMinuteBubble: true
                            property bool showDots: true
                        }
                        property JsonObject scallop_number_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property bool boldFont: true
                            property bool useBlackBg: false
                            property bool enableGlassReflection: false
                            property bool showHourHand: true
                            property bool showMinuteBubble: true
                            property bool showDots: true
                        }
                        property JsonObject circle_pointer_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property bool boldFont: true
                            property bool useBlackBg: false
                            property bool enableGlassReflection: false
                            property bool showDots: true
                        }
                        property JsonObject triple_ring_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property bool boldFont: true
                            property bool useBlackBg: false
                            property bool enableGlassReflection: false
                        }
                        property JsonObject photo_plain_1x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string imagePath: ""
                        }
                        property JsonObject photo_plain_2x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string imagePath: ""
                        }
                        property JsonObject photo_plain_1x2: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string imagePath: ""
                        }
                        property JsonObject photo_1x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string backgroundShape: "Cookie9Sided"
                            property string imagePath: ""
                        }
                        property JsonObject android_search_bar: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string aspectRatio: "0.5x2"
                            property string action1: "music_rec"
                            property string action2: "ai_chat"
                            property string action3: "search"
                        }
                        property JsonObject search_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string aspectRatio: "0.5x2"
                            property string action1: "ai_chat"
                            property string action2: "music_rec"
                            property string action3: "search"
                            property string aiLogo: "gemini"
                            property string outerLeftIcon: "spark"
                            property bool useMaterialSymbolForOuterLeftIcon: false
                        }
                        property JsonObject resource_cpu_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string aspectRatio: "2x0.5"
                            property bool showDetails: true
                        }
                        property JsonObject resource_ram_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string aspectRatio: "2x0.5"
                            property bool showDetails: true
                        }
                        property JsonObject resource_disk_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string aspectRatio: "2x0.5"
                            property bool showDetails: true
                        }
                        property JsonObject resource_columns: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string orientation: "horizontal"
                            property list<string> items: ["cpu", "ram", "disk"]
                            property bool showLabels: true
                        }
                        property JsonObject resource_tiles: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string orientation: "horizontal"
                            property list<string> items: ["cpu", "ram", "disk"]
                            property bool showOrnament: true
                            property bool showDetail: true
                        }
                        property JsonObject resource_fill_cards: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property string orientation: "horizontal"
                            property bool enableCpu: true
                            property bool enableRam: true
                            property bool enableDisk: true
                        }
                        property JsonObject clock_hour_shape: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showMinutes: true
                        }
                        property JsonObject clock_bloom: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool filled: false
                        }
                        property JsonObject clock_capsule: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showDate: true
                        }
                        property JsonObject clock_dome: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showDate: true
                        }
                        property JsonObject clock_totem: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showWeek: true
                        }
                        property JsonObject clock_type_weight: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showBackground: true
                            property bool textShadow: true
                            property bool weightFollowsMinutes: true
                        }
                        property JsonObject clock_type_width: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showBackground: true
                            property bool textShadow: true
                            property bool widthFollowsHour: true
                            property bool showPartOfDay: true
                        }
                        property JsonObject clock_type_stack: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showBackground: true
                            property bool textShadow: true
                            property bool heavyTop: true
                        }
                        property JsonObject clock_numeral: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showBackground: true
                            property bool textShadow: true
                            property bool romanNumerals: false
                            property bool showDate: true
                        }
                        property JsonObject clock_duo: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showBackground: true
                            property bool textShadow: true
                            property bool wavyRing: true
                            property bool showNumerals: true
                        }
                        property JsonObject grid_card_clock: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                        }
                        property JsonObject at_a_glance: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property int widgetSize: 100
                            property int widthCells: 3
                            property bool dualColumnMode: false
                            property list<string> servicePriority: ["media", "calendar", "sports", "todo", "email", "localsend", "kdeconnect", "fallback"]
                            property bool enableMedia: true
                            property bool enableCalendar: true
                            property bool enableSports: true
                            property bool enableTodo: true
                            property bool enableEmail: true
                            property bool enableLocalSend: true
                            property bool enableKdeConnect: true
                            property bool enableWeather: true
                            property int calendarWindowMinutes: 60
                            property int sportsWindowHours: 12
                            property bool showLocation: true
                            property bool showServiceLabel: false
                            property bool showSeparators: true
                            property bool animateContent: true
                        }
                        property JsonObject weather: JsonObject {
                            property bool enable: false
                            property string style: "default"
                            property string backgroundShape: "Cookie9Sided"
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 100
                            property bool expressiveColors: false
                        }
                        property JsonObject weather_forecast: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: true
                        }
                        property JsonObject weather_card: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: true
                        }
                        property JsonObject weather_icon: JsonObject {
                            property bool enable: false
                            property string backgroundShape: "Cookie9Sided"
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: true
                        }
                        property JsonObject weather_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: true
                        }
                        property JsonObject weather_circle: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: true
                        }
                        property JsonObject nothing_weather_circle: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject easyeffects_preset_portrait: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject easyeffects_preset_landscape: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject volume_mute_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject wifi_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject bluetooth_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject mic_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject dark_mode_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject screen_record_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject easy_effects_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject nothing_ring_media: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject weather_typography: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: true
                        }
                        property JsonObject weather_monolith: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject weather_daylight: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject weather_ranges: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject weather_ribbon: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject weather_collage: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject weather_pattern: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject weather_silhouette: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject weather_strip: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject weather_dial: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject wellbeing_screen_ring: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject wellbeing_limits: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject wellbeing_bedtime: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject wellbeing_break: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property int breakEveryMinutes: 50
                        }
                        property JsonObject wellbeing_day: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject people_birthday: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject people_birthdays: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject people_holiday: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject people_countdowns: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property list<var> events: []
                        }
                        property JsonObject people_favorites: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject home_devices: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                        }
                        property JsonObject weather_hourly: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: true
                        }
                        property JsonObject date: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 100
                            property real y: 100
                            property bool expressiveColors: false
                        }
                        property JsonObject calendar_minimal: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject calendar_grid: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject calendar_agenda: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject calendar_next_event: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject calendar_pill: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject calendar_date_stack: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showShape: true
                            property bool showWeekNumber: true
                        }
                        property JsonObject calendar_date_banner: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool italicHeadline: true
                            property bool showNextEvent: true
                        }
                        property JsonObject calendar_week_strip: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showEventDots: true
                            property bool dimPastDays: true
                        }
                        property JsonObject calendar_week_agenda: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property int maxEventsPerDay: 2
                            property bool dimPastDays: true
                        }
                        property JsonObject calendar_month_tall: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool showEventDots: true
                            property bool showOtherMonths: false
                        }
                        property JsonObject calendar_date_type: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool heavyFirst: true
                            property bool accentWord: false
                        }
                        property JsonObject calendar_date_shapes: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property string dayShape: "Clover4Leaf"
                            property bool showWeekShapes: true
                        }
                        property JsonObject calendar_upcoming_3days: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject photo: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property string imagePath: ""
                            property bool expressiveColors: false
                        }
                        property JsonObject photo_weather_2x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property string imagePath: ""
                            property bool showOverlay: true
                            property bool expressiveColors: false
                        }
                        property JsonObject photo_pill_2x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property string imagePath: ""
                            property bool showOverlay: true
                            property bool expressiveColors: false
                        }
                        property JsonObject photo_minimal_temp_2x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property string imagePath: ""
                            property bool showOverlay: true
                            property bool expressiveColors: false
                        }
                        property JsonObject bluetooth_battery: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject bluetooth_headphone: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool halfSize: true
                            property bool expressiveColors: false
                        }
                        property JsonObject mobile_battery: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject bluetooth_headphone_cookie: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property string materialShape: "Cookie12Sided"
                            property bool expressiveColors: false
                        }
                        property JsonObject bluetooth_fill_cards: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject pc_battery_bars: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject pc_battery_cable: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject devices_battery_list: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject devices_battery_list_1x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject bluetooth_earbuds_stem: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject email_inbox: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject email_inbox_2x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject quote: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                            property string quoteText: ""
                            property real fontSize: 16
                        }
                        property JsonObject quick_actions: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                            property string bottomButton1: "translator"
                            property string bottomButton2: "phone"
                        }
                        property JsonObject ai_chat: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject notes_widget: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject notes_widget_2x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                        }
                        property JsonObject media_cd: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool dynamicAlbumColors: false
                            property bool enableShadows: false
                            property bool enableInnerShadow: false
                            property int widgetSize: 100
                        }
                        property JsonObject media_poster: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool dynamicAlbumColors: false
                            property string artShape: "Puffy"
                            property bool accentTitle: true
                            property bool showPlayLabel: true
                        }
                        property JsonObject media_deck: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool dynamicAlbumColors: false
                            property bool showPlayerChip: true
                            property bool showTimes: true
                        }
                        property JsonObject media_halo: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool dynamicAlbumColors: false
                            property bool morphArt: true
                            property bool wavyRing: true
                        }
                        property JsonObject media_cover: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property int widgetSize: 100
                            property bool dynamicAlbumColors: false
                            property int blurStrength: 70
                            property bool artistChip: true
                        }
                        property JsonObject compact_media: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool dynamicAlbumColors: false
                            property string backgroundShape: "Rectangle"
                            property bool enableShadows: false
                            property bool enableInnerShadow: false
                            property int widgetSize: 100
                        }
                        property JsonObject todo_focus: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property bool showPosition: true
                        }
                        property JsonObject todo_board: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject todo_column: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property bool showProgress: true
                        }
                        property JsonObject timer_pomodoro: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property bool wavyRing: true
                        }
                        property JsonObject timer_stopwatch: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject timer_countdown: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject translator_widget: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property list<string> quickLanguages: ["en", "pt-BR", "es", "fr", "de", "ja"]
                        }
                        property JsonObject phone_key: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject phone_deck: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject phone_tower: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject send_drop: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property string backend: "kdeconnect"
                            property string kdeDevice: ""
                            property string localsendIp: ""
                            property string localsendAlias: ""
                        }
                        property JsonObject converter_2x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property string category: "length"
                            property string from: "cm"
                            property string to: "in"
                            property real value: 1
                        }
                        property JsonObject shelf_1x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject shelf_2x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject shelf_1x2: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject favorites_1x1: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property bool showLabels: true
                        }
                        property JsonObject favorites_row: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property bool showLabels: true
                        }
                        property JsonObject search_pixel: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property string logo: "google"
                            property string hint: ""
                            property string action1: "lens"
                            property string action2: "music_rec"
                            property string action3: "ai_chat"
                        }
                        property JsonObject search_shortcuts: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                            property string hint: ""
                            property string barAction: "ai_chat"
                            property string shortcut1: "clipboard"
                            property string shortcut2: "emojis"
                            property string shortcut3: "files"
                            property string shortcut4: "lens"
                        }
                        property JsonObject session_grid: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject water_glass: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 400
                            property real y: 120
                            property int widgetSize: 100
                        }
                        property JsonObject water_reminder: JsonObject {
                            property bool enable: false
                            property string placementStrategy: "free"
                            property real x: 200
                            property real y: 200
                            property bool expressiveColors: false
                            property int dailyGoal: 8
                            property int intervalHours: 2
                            property string reminderText: "Time to hydrate! 💧"
                        }
                        property bool enableInnerShadow: false
                        property bool enableShadows: false
                        property bool enableGrid: false
                        property bool enableSnap: true
                        property real widgetsScale: 1.0
                        property bool lockWidgetPositions: false
                    }
                    property list<var> activeWidgets: []
                    property bool scaleLargeWallpapers: false
                    property string centeredBackground: "#000000"
                    property bool animateWallpaperChanges: true
                    property string wallpaperAnimation: ""
                    property bool zoomOutEnabled: true
                    property bool useBackgroundOverviewAlways: false
                    property real desktopIconScale: 1.5
                    property bool desktopIconsLocked: false
                    property JsonObject desktopIcons: JsonObject {
                        property string spacing: "normal"
                        property bool autoArrange: false
                        property string origin: "topLeft"
                        property string flow: "columns"
                        property bool avoidPanels: true
                        property int margin: 12
                        property string sortBy: "name"
                        property bool sortDescending: false
                        property bool keepSorted: false
                        property bool stacks: false
                        property bool hidden: false
                        property string labels: "always"
                        property int labelLines: 2
                        property string labelStyle: "auto"
                        property string iconBackground: "none"
                        property bool runningBadges: true
                        property bool notificationBadges: true
                        property bool linkBadges: true
                        property list<var> groups: []
                        property int groupColumns: 3
                        property bool shelf: false
                        property bool iconShadow: false
                        property string groupShape: "auto"
                        property string groupColor: "auto"
                        property string groupIconMask: "auto"
                    }
                    property bool windowZoomOnOverview: true
                    property bool windowZoomLiveCapture: true
                    property string overviewBackgroundStyle: ""
                    property bool realGnomeAllMonitors: false
                    property bool materialShapeShadow: false
                    property real materialShapeScale: 1.0
                    property bool cheatsheetZoomOut: true
                    property bool overviewZoomOut: true
                    property bool workspaceBlur: false
                    property string wallpaperPath: ""
                    property string lockscreenWallpaperPath: ""
                    property bool useSeparateLockscreenWallpaper: false
                    property string lightModeWallpaperPath: ""
                    property bool useSeparateLightModeWallpaper: false
                    property list<var> monitorWallpapers: []
                    property string thumbnailPath: ""
                    property string videoBackend: "mpvpaper"
                    property bool videoPauseWhenWindowsOpen: false
                    property bool videoPauseOnLock: true
                    property list<var> videoFrameTimes: []
                    property bool videoDownscale: true
                    property bool upscaylPrompt: true
                    property string upscaylModel: "upscayl-standard-4x"
                    property string videoPlaybackSource: ""
                    property string videoPlaybackPath: ""
                    property bool hideWhenFullscreen: true
                    property bool useWallpaperEngine: false
                    property string wallpaperEngineId: ""
                    property string wallpaperEngineAssetsPath: ""
                    property bool wpeSilent: true
                    property real wpeVolume: 50
                    property bool wpeNoAutoMute: false
                    property bool wpeNoAudioProcessing: false
                    property int wpeFps: 30
                    property string wpeScreenSpan: ""
                    property string wpeScaling: "default"
                    property bool wpeDisableMouse: false
                    property bool wpeDisableParallax: false
                    property bool wpeNoFullscreenPause: false
                    property bool wpePauseWhenWindowsOpen: false
                    property int zoomOutStyle: 2
                    property bool blurWhenWindowsOpen: true
                    property int blurWhenWindowsOpenRadius: 41
                    property JsonObject gradientBlur: JsonObject {
                        property bool enable: false
                        property int radius: 50
                        property string direction: "top-to-bottom"
                    }
                    property JsonObject depthEffect: JsonObject {
                        property bool enable: false
                        property string model: ""
                        property bool outline: false
                        property bool notify: true
                        property list<var> wallpapers: []
                    }
                    property JsonObject parallax: JsonObject {
                        property bool vertical: false
                        property bool autoVertical: false
                        property bool enableWorkspace: true
                        property real workspaceZoom: 1.07
                        property bool enableSidebar: true
                        property real widgetsFactor: 1.2
                        property bool loop: true
                        property bool invertHorizontal: false
                        property bool invertVertical: false
                        property int intensity: 4
                    }
                    property JsonObject mediaMode: JsonObject {
                        property bool immersive: false
                        property bool kineticLyrics: false
                        property bool kineticFisheye: false
                        property bool togglePerMonitor: true
                        property string backgroundShape: "Square"
                        property bool enableBackgroundAnimation: true
                        property bool changeShellColor: true
                        property int backgroundOpacity: 50
                        property int backgroundBlurRadius: 120
                        property int visualizerMode: 0
                        property bool showLyrics: true
                        property bool showPlayerSwitcher: true
                        property bool showSeekBar: true
                        property bool showVolumeSlider: true
                        property int lyricsOffsetMs: 0
                        property JsonObject backgroundAnimation: JsonObject {
                            property bool enable: true
                            property int speedScale: 10
                        }
                        property JsonObject syllable: JsonObject {
                            property int textHighlightStyle: 1
                        }
                        property JsonObject musicVideo: JsonObject {
                            property bool enable: true
                            property int maxResolution: 1080
                            property bool dimBackground: true
                            property int dimOpacity: 60
                            property string searchSuffix: "official music video"
                            property int videoSamplingInterval: 200
                        }
                        property JsonObject crossfade: JsonObject {
                            property bool enable: false
                            property int durationSec: 3
                        }
                    }
                }
                property JsonObject dynamicIsland: JsonObject {
                    property bool enable: false
                    property string style: "pills"
                    property JsonObject monitor: JsonObject {
                        property bool followFocus: true
                        property string name: ""
                    }
                    property JsonObject behavior: JsonObject {
                        property bool autoHide: false
                        property bool hideOnFullscreen: true
                        property int sideExpandDwellMs: 160
                        property int dashboardDwellMs: 320
                        property int collapseGraceMs: 450
                        property int quietWindowMs: 1200
                        property bool holdToReveal: false
                        property int holdToRevealMs: 700
                        property bool keepDashboardLoaded: true
                    }
                    property JsonObject appearance: JsonObject {
                        property int height: 42
                        property bool dropShadow: true
                        property string surface: "layer"
                    }
                    property JsonObject notch: JsonObject {
                        property bool centerInBar: false
                        property bool clickToExpand: false
                        property bool singleWidgetExpanded: false
                    }
                    property JsonObject pills: JsonObject {
                        property int height: 38
                        property int gap: 8
                        property int maxIslands: 3
                        property bool gooeyMorph: true
                    }
                    property JsonObject dashboard: JsonObject {
                        property list<string> pages: ["controls", "notifications", "widgets", "wallpapers", "workspaces"]
                        property bool showActivityHero: true
                        property string photoWidgetPath: ""
                        property JsonObject photoWidgetImages: JsonObject {}
                        property JsonObject quickToggles: JsonObject {
                            property int columns: 6
                            property int rows: 6
                            property int layoutVersion: 2
                            property list<var> pages: [[
                                { "id": "dashboardToolbar", "type": "dashboardToolbar", "sizeW": 2, "sizeH": 1 },
                                { "id": "network", "type": "network", "sizeW": 2, "sizeH": 1 },
                                { "id": "bluetooth", "type": "bluetooth", "sizeW": 2, "sizeH": 1 },
                                { "id": "volumeSlider", "type": "volumeSlider", "sizeW": 3, "sizeH": 1 },
                                { "id": "brightnessSlider", "type": "brightnessSlider", "sizeW": 3, "sizeH": 1 },
                                { "id": "darkMode", "type": "darkMode", "sizeW": 2, "sizeH": 1 },
                                { "id": "nightLight", "type": "nightLight", "sizeW": 2, "sizeH": 1 },
                                { "id": "idleInhibitor", "type": "idleInhibitor", "sizeW": 2, "sizeH": 1 },
                                { "id": "mediaWidget", "type": "mediaWidget", "sizeW": 4, "sizeH": 2 },
                                { "id": "notifications", "type": "notifications", "sizeW": 1, "sizeH": 1 },
                                { "id": "mic", "type": "mic", "sizeW": 1, "sizeH": 1 },
                                { "id": "screenSnip", "type": "screenSnip", "sizeW": 1, "sizeH": 1 },
                                { "id": "colorPicker", "type": "colorPicker", "sizeW": 1, "sizeH": 1 },
                                { "id": "powerProfile", "type": "powerProfile", "sizeW": 2, "sizeH": 1 },
                                { "id": "audio", "type": "audio", "sizeW": 2, "sizeH": 1 },
                                { "id": "screenRecord", "type": "screenRecord", "sizeW": 2, "sizeH": 1 }
                        ]]
                        }
                    }
                    property JsonObject widgets: JsonObject {
                        property JsonObject clock: JsonObject {
                            property bool enable: true
                            property bool showDate: true
                            property int notchHeight: 36
                        }
                        property JsonObject media: JsonObject {
                            property bool enable: true
                            property string side: "right"
                            property int notchHeight: 52
                        }
                        property JsonObject workspaces: JsonObject {
                            property bool enable: true
                            property string side: "left"
                            property int ttlMs: 2000
                            property bool ignoreSpecial: true
                            property int notchHeight: 36
                        }
                        property JsonObject notification: JsonObject {
                            property bool enable: true
                            property int ttlMs: 4500
                            property int notchHeight: 60
                            property bool oneLine: false
                        }
                        property JsonObject osd: JsonObject {
                            property bool enable: true
                            property int notchHeight: 72
                        }
                        property JsonObject ai: JsonObject {
                            property bool enable: true
                            property string side: "right"
                            property bool processFallback: false
                            property int notchHeight: 36
                        }
                        property JsonObject clipboard: JsonObject {
                            property bool enable: true
                            property int ttlMs: 2500
                            property int notchHeight: 36
                        }
                        property JsonObject timer: JsonObject {
                            property bool enable: true
                            property string side: "left"
                            property int notchHeight: 36
                        }
                        property JsonObject recording: JsonObject {
                            property bool enable: true
                            property string side: "left"
                            property int notchHeight: 36
                        }
                        property JsonObject dictation: JsonObject {
                            property bool enable: true
                            property string side: "left"
                            property int notchHeight: 44
                        }
                        property JsonObject battery: JsonObject {
                            property bool enable: true
                            property int ttlMs: 5000
                            property int notchHeight: 36
                        }
                        property JsonObject wifi: JsonObject {
                            property bool enable: true
                            property int ttlMs: 3000
                            property int notchHeight: 36
                        }
                        property JsonObject bluetooth: JsonObject {
                            property bool enable: true
                            property int ttlMs: 3000
                            property int notchHeight: 88
                        }
                        property JsonObject keyboard: JsonObject {
                            property bool enable: true
                            property string side: "left"
                            property int notchHeight: 36
                        }
                        property JsonObject localSend: JsonObject {
                            property bool enable: true
                            property bool kdeConnectColumn: true
                            property int notchHeight: 42
                        }
                        property JsonObject progress: JsonObject {
                            property bool enable: true
                            property string side: "left"
                            property int notchHeight: 48
                        }
                        property JsonObject mode: JsonObject {
                            property bool enable: true
                            property int ttlMs: 3000
                            property int notchHeight: 36
                        }
                        property JsonObject update: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject search: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject wallpaper: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject session: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject colorPicker: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject privacy: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject phoneCall: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject fingerprint: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject askpass: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject alarm: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject windowSwitcher: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject reminder: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject reminderSoon: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject songRec: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject sports: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject vpn: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject discordVoice: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject phoneLink: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject phoneMirror: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject earbuds: JsonObject {
                            property bool enable: false
                            property string side: "right"
                            property int notchHeight: 36
                        }
                        property JsonObject btPhone: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject weather: JsonObject {
                            property bool enable: false
                            property string side: "right"
                            property int notchHeight: 36
                        }
                        property JsonObject batteryGlance: JsonObject {
                            property bool enable: false
                            property string side: "right"
                            property int notchHeight: 36
                        }
                        property JsonObject systemTray: JsonObject {
                            property bool enable: false
                            property string side: "right"
                        }
                        property JsonObject easyEffects: JsonObject {
                            property bool enable: true
                            property string side: "right"
                        }
                        property JsonObject health: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject teleprompter: JsonObject {
                            property bool enable: false
                            property int lines: 2
                            property int expandedLines: 5
                            property int width: 520
                            property int fontSize: 22
                            property bool bold: true
                            property int speed: 45
                            property bool loop: false
                            property int countdownSeconds: 3
                            property bool mirror: false
                            property bool showProgress: true
                            property bool holdVisible: true
                            property string text: ""
                            property int finishHoldSeconds: 4
                        }
                    }
                }
                property JsonObject bar: JsonObject {
                    property bool borderless: false
                    property bool expressiveGroupColor: false
                    property JsonObject clock: JsonObject {
                        property string colorMode: "primary"
                        property bool showSeconds: false
                        property bool secondaryOpposite: false
                        property bool showPrimary: true
                        property bool showSecondary: true
                        property bool swapPrimaryWithSecondary: false
                    }
                    property JsonObject styles: JsonObject {
                        property string activeWindow: "default"
                        property string clock: "expressive"
                        property string media: "default"
                        property string notification: "default"
                        property string utilButtons: "expressive"
                        property string workspaces: "default"
                        property string weather: "expressive"
                        property string dashboard: "expressive"
                        property string resources: "expressive"
                        property string policies: "expressive"
                        property string power: "expressive"
                        property string battery: "expressive"
                        property string systray: "expressive"
                        property string bluetooth: "expressive"
                        property string keyboard: "expressive"
                        property string sports: "expressive"
                        property string portWatcher: "expressive"
                        property string networkSpeed: "default"
                        property string aiPlanUsage: "expressive"
                        property string passwordManager: "expressive"
                        property string search: "default"
                        property string date: "default"
                        property string timer: "expressive"
                        property string recordIndicator: "expressive"
                    }
                    property JsonObject activeWindow: JsonObject {
                        property string colorMode: "primary"
                        property bool fixedSize: false
                        property int customSize: 225
                        property bool showOnAllMonitors: false
                        property bool animateTransition: true
                    }
                    property JsonObject weatherWidget: JsonObject {
                        property string horizonVariant: "balanced"
                        property string tesseraVariant: "paired"
                        property string sculptVariant: "poster"
                        property bool sculptShowDetails: true
                        property string colorMode: "tonal"
                    }
                    property JsonObject autoHide: JsonObject {
                        property bool enable: false
                        property string mode: "instant"
                        property int hoverRegionWidth: 2
                        property int hoverDelay: 0
                        property bool pushWindows: false
                        property JsonObject showWhenPressingSuper: JsonObject {
                            property bool enable: true
                            property int delay: 140
                        }
                    }
                    property bool bottom: false
                    property int cornerStyle: 0
                    property bool floatStyleShadow: true
                    property bool dropShadow: false
                    property int dynamicIslandSpacingHorizontal: 48
                    property int dynamicIslandSpacingVertical: 16
                    property bool dynamicIslandLoadBalance: true
                    property JsonObject dynamicIsland: JsonObject {
                        property JsonObject notchMode: JsonObject {
                            property bool enable: false
                            property int expandAnimDuration: 250
                            property int fadeDelay: 0
                            property list<string> visibleWidgets: []
                            property bool overlapApps: false
                        }
                    }
                    property JsonObject floatingNotch: JsonObject {
                        property bool enable: false
                        property bool autoHide: false
                        property int hoverExpandDelayMs: 600
                        property string shape: "notch"
                        property bool auxiliaryBubble: true
                        property bool integratedWallpaperBrowser: true
                        property string wallpaperBrowserStyle: "row"
                        property bool integratedOverview: true
                        property bool integratedSessionMenu: true
                        property bool integratedPopups: true
                        property bool askpassSudo: false
                        property bool askpassTerminal: false
                        property bool askpassPolkit: false
                        property bool askpassSsh: false
                        property string askpassStyle: "card"
                        property string askpassTerminalStyle: "pill"
                        property bool dropShadow: false
                        property bool onlyShowOnSingleMonitor: false
                        property string singleMonitorName: ""
                        property bool disableWorkspaces: false
                        property bool disableWorkspacesBubble: false
                        property bool disableKeyboard: false
                        property bool disableWifi: false
                        property bool disableBluetooth: false
                        property bool disableMedia: false
                        property bool pinMediaBubble: false
                        property bool disableNotification: false
                        property bool disableOsd: false
                        property bool disableRecording: false
                        property bool disableDictation: false
                        property bool disableTimer: false
                        property bool disableClipboard: false
                        property bool disableLocalSend: false
                        property bool disableKdeConnectInLocalSend: false
                        property bool disableProgress: false
                        property bool disableBattery: false
                        property bool disableEarbuds: true
                        property bool disableWeather: true
                        property bool disableBatteryGlance: true
                        property bool disableAiStatus: false
                        property bool disableMode: false
                        property bool disableUpdate: false
                        property bool disablePrivacy: false
                        property bool disablePhoneCall: false
                        property bool disableFingerprint: false
                        property bool disableAlarm: false
                        property bool disableWindowSwitcher: false
                        property bool disableReminder: false
                        property bool disableReminderSoon: false
                        property bool disableSongRec: false
                        property bool disableSports: false
                        property bool disablePhoneLive: false
                        property bool disableVpn: false
                        property bool disableDiscordVoice: false
                        property bool disablePhoneLink: false
                        property bool disablePhoneMirror: false
                        property bool disableSystemTray: true
                        property bool disableEasyEffects: false
                        property bool disableHealth: false
                        property bool clickToExpand: false
                        property bool centerInBar: false
                    }
                    property int barGroupStyle: 0
                    property string topLeftIcon: "spark"
                    property bool useMaterialSymbolForTopLeftIcon: false
                    property int barBackgroundStyle: 1
                    property bool transparentGlow: true
                    property bool expressiveColors: false
                    property string expressiveColorTheme: "content"
                    property bool amoledBackground: false
                    property bool verbose: true
                    property bool vertical: true
                    property bool enableVolumeScroll: true
                    property bool enableBrightnessScroll: true
                    property bool sidebarClickOpen: true
                    property JsonObject mediaPlayer: JsonObject {
                        property string colorMode: "primary"
                        property string popupStyle: "android"
                        property bool expressivePopup: false
                        property bool useFixedSize: false
                        property int customSize: 200
                        property int maxSize: 400
                        property bool enableVolumeScroll: false
                        property JsonObject artwork: JsonObject {
                            property bool enable: false
                        }
                        property JsonObject lyrics: JsonObject {
                            property bool enable: true
                            property int customSize: 300
                            property string style: "scroller"
                            property bool useGradientMask: true
                        }
                    }
                    property JsonObject resources: JsonObject {
                        property string colorMode: "primary"
                        property string sculptVariant: "pressure"
                        property bool showPercentageText: true
                        property bool alwaysShowRam: true
                        property bool alwaysShowCpu: true
                        property bool alwaysShowCpuTemp: false
                        property bool alwaysShowDisk: false
                        property bool alwaysShowSwap: false
                        property int memoryWarningThreshold: 95
                        property int swapWarningThreshold: 85
                        property int cpuWarningThreshold: 90
                        property bool expressivePopup: true
                        property bool showDocker: true
                    }
                    property JsonObject aiPlanUsage: JsonObject {
                        property string colorMode: "primary"
                        property bool enabled: true
                        property bool autoRefresh: true
                        property int refreshInterval: 300000
                        property bool claudeNetworkEnabled: true
                        property list<string> enabledProviders: ["chatgpt", "claude", "antigravity"]
                        property string visualization: "resource"
                        property string percentMode: "remaining"
                        property bool showWindowLabel: false
                        property bool hideWhenUnavailable: false
                        property int lowRemainingThreshold: 20
                    }
                    property JsonObject networkSpeed: JsonObject {
                        property string mode: "both"
                        property string unit: "bytes"
                        property string expressiveVariant: "capsule"
                        property string colorMode: "primary"
                        property bool showUnit: true
                        property bool compact: false
                        property bool hideWhenOffline: false
                    }
                    property JsonObject passwordManager: JsonObject {
                        property string colorMode: "primary"
                        property string provider: "auto"
                        property int clipboardClear: 30
                        property int autoLock: 15
                        property bool lockWithScreen: true
                        property bool suggestForWindow: true
                    }
                    property JsonObject portWatcher: JsonObject {
                        property string colorMode: "primary"
                        property bool enabled: true
                        property bool autoRefresh: true
                        property int refreshInterval: 5000
                        property bool showTcp: true
                        property bool showUdp: true
                        property bool showLoopback: true
                        property bool showSystem: false
                        property bool exposedOnly: false
                        property bool notifyNewExposed: false
                        property bool hideWhenEmpty: false
                        property int minPort: 1
                        property int maxPort: 32767
                        property string watchPorts: ""
                        property string ignorePorts: ""
                        property string ignoreProcesses: ""
                        property string sortMode: "port"
                    }
                    property JsonObject privacyPill: JsonObject {
                        property bool enabled: true
                        property bool watchCamera: true
                        property bool watchMicrophone: true
                        property bool watchScreen: true
                        property bool watchLocation: false
                        property int pollInterval: 1200
                        property int expandDuration: 4000
                        property bool collapseToDot: true
                        property bool showAppNames: true
                        property string ignoreApps: ""
                    }
                    property JsonObject searchWidget: JsonObject {
                        property string sizeMode: "compact"
                        property string sculptVariant: "field"
                        property string colorMode: "tonal"
                        property bool showShortcutHint: true
                    }
                    property JsonObject dateWidget: JsonObject {
                        property string expressiveVariant: "stack"
                        property string neuralVariant: "orbit"
                        property string colorMode: "tonal"
                        property bool uppercase: true
                        property bool showYear: false
                    }
                    property JsonObject clockWidget: JsonObject {
                        property string neuralVariant: "orbit"
                        property string reliefVariant: "split"
                        property string colorMode: "tonal"
                        property bool showMeridiem: true
                    }
                    property JsonObject sports: JsonObject {
                        property string colorMode: "primary"
                        property bool enable: true
                        property bool showBRA: true
                        property bool showBUND: false
                        property bool showCL: true
                        property bool showCLA: true
                        property bool showEPL: true
                        property bool showLIGA: true
                        property bool showLIG1: false
                        property bool showSERA: false
                        property bool showUECL: false
                        property bool showUEL: false
                        property bool showWC: true
                        property bool showWWC: false
                        property list<var> monitoredLeagues: [
                        {
                            "enabled": true,
                            "league": "bra.1",
                            "name": "Brasileir\u00e3o",
                            "sport": "soccer"
                        },
                        {
                            "enabled": true,
                            "league": "eng.1",
                            "name": "Premier League",
                            "sport": "soccer"
                        },
                        {
                            "enabled": true,
                            "league": "uefa.champions",
                            "name": "Champions League",
                            "sport": "soccer"
                        }
                    ]
                        property bool apiEnabled: true
                        property string teamFilter: ""
                        property list<var> followedTeams: []
                        property int updateInterval: 60
                        property int maxCardsPopup: 4
                        property int showBeforeHours: 12
                        property int showAfterMinutes: 180
                        property string activeGameId: ""
                        property bool goalAnimation: true
                        property bool cardAnimation: true
                    }
                    property list<string> screenList: []
                    property bool onlyShowOnSingleMonitor: false
                    property string singleMonitorName: ""
                    property JsonObject timers: JsonObject {
                        property string colorMode: "primary"
                        property string sculptVariant: "squeeze"
                        property bool showPomodoro: true
                        property bool showStopwatch: true
                        property bool showCountdowns: true
                    }
                    property JsonObject utilButtons: JsonObject {
                        property string colorMode: "primary"
                        property string sculptVariant: "toolbar"
                        property bool showScreenSnip: false
                        property bool showColorPicker: true
                        property bool showMicToggle: false
                        property bool showKeyboardToggle: false
                        property bool showDarkModeToggle: false
                        property bool showPerformanceProfileToggle: false
                        property bool showScreenRecord: true
                        property bool isRecording: false
                        property bool showWallpaperToggle: true
                        property bool showPhoneMirror: false
                        property bool showLiveDraw: true
                    }
                    property JsonObject workspaces: JsonObject {
                        property string colorMode: "primary"
                        property bool monochromeIcons: false
                        property int shown: 5
                        property bool showAppIcons: false
                        property bool alwaysShowNumbers: true
                        property int showNumberDelay: 300
                        property list<string> numberMap: []
                        property bool useWorkspaceMap: false
                        property list<var> workspaceMap: [0, 10]
                        property int maxWindowCount: 2
                        property bool useNerdFont: false
                        property int activeIndicatorOpacity: 100
                        property bool dynamicWorkspaces: false
                        property bool useMaterialShapeForActiveIndicator: false
                        property bool useRandomShapeForActiveIndicator: true
                        property bool useDirectionArrowForActiveIndicator: false
                        property string activeIndicatorShape: "Pentagon"
                        property bool dockShowActiveIndicator: true
                        property bool dockShowWindowDots: true
                        property bool dockHoverEffect: true
                        property bool dockShowAppIcons: true
                        property JsonObject arranger: JsonObject {
                            property bool autoCloseGaps: false
                            property string currentGap: "onswitch"
                            property int delay: 600
                        }
                    }
                    property JsonObject weather: JsonObject {
                        property bool enable: false
                        property bool enableGPS: true
                        property string city: ""
                        property bool useUSCS: false
                        property int fetchInterval: 10
                    }
                    property JsonObject indicators: JsonObject {
                        property JsonObject notifications: JsonObject {
                            property bool showUnreadCount: true
                        }
                        property JsonObject record: JsonObject {
                            property bool minimal: false
                            property string expressiveVariant: "capsule"
                            property string neuralVariant: "duo"
                            property string colorMode: "alert"
                            property bool showLabel: true
                            property bool animateDigits: true
                        }
                    }
                    property JsonObject dashboardButton: JsonObject {
                        property string colorMode: "primary"
                        property string orbVariant: "filled"
                        property string sculptVariant: "tile"
                        property bool showCaffeine: true
                        property bool showVolume: false
                        property bool showMic: true
                        property bool showNetwork: true
                        property bool showBluetooth: true
                        property bool showVpn: true
                        property bool showTailscale: true
                        property bool showNotifications: true
                        property bool showPomodoro: true
                        property bool showStopwatch: true
                        property bool showCountdowns: true
                        property bool showEasyEffects: true
                        property bool showDns: true
                        property bool showGameMode: true
                        property bool showPowerProfile: false
                        property bool showMusicRecognition: true
                        property bool showAlarms: true
                    }
                    property JsonObject layouts: JsonObject {
                        property list<var> left: [
                        {
                            "centered": false,
                            "id": "policies_panel_button",
                            "visible": true
                        },
                        {
                            "centered": false,
                            "id": "workspaces",
                            "visible": true
                        },
                        {
                            "centered": false,
                            "id": "record_indicator",
                            "visible": false
                        },
                        {
                            "centered": false,
                            "id": "mode_indicator",
                            "visible": false
                        }
                    ]
                        property list<var> center: [
                        {
                            "centered": false,
                            "id": "clock",
                            "visible": true
                        },
                        {
                            "centered": false,
                            "id": "weather",
                            "visible": true
                        }
                    ]
                        property list<var> right: [
                        {
                            "centered": false,
                            "id": "system_tray",
                            "visible": true
                        },
                        {
                            "centered": false,
                            "id": "dashboard_panel_button",
                            "visible": true
                        },
                        {
                            "centered": false,
                            "id": "power",
                            "visible": true
                        }
                    ]
                    }
                    property JsonObject tooltips: JsonObject {
                        property bool enableTooltips: true
                        property bool enablePopups: true
                        property bool clickToShow: false
                        property bool compactPopups: false
                        property real popupScaleMultiplier: 1.0
                        property int closeDelay: 50
                        property bool enableColorPickerPopup: true
                        property bool enableBluetoothConnectionPopup: true
                        property bool enableDisplayModesPopup: true
                        property bool displayModesOnHotplug: true
                        property bool enableKeyboardLayoutTransitionPopup: true
                    }
                    property JsonObject keyboardLayout: JsonObject {
                        property string colorMode: "primary"
                        property string sculptVariant: "selector"
                        property bool sculptShowName: true
                        property bool secondaryOpposite: false
                        property bool showSecondary: true
                        property bool showPrimary: true
                        property bool swapPrimaryWithSecondary: false
                        property bool uppercaseLayout: false
                    }
                    property JsonObject battery: JsonObject {
                        property string colorMode: "primary"
                        property bool secondaryOpposite: true
                        property bool showPrimary: true
                        property bool showSecondary: true
                        property bool swapPrimaryWithSecondary: false
                        property bool showPercentageInsideBattery: false
                        property string showPercentage: "off"
                        property bool colorByPowerProfile: true
                    }
                    property JsonObject systray: JsonObject {
                        property string colorMode: "neutral"
                    }
                    property JsonObject bluetooth: JsonObject {
                        property string colorMode: "primary"
                        property string sculptVariant: "ring"
                        property bool sculptShowName: true
                    }
                    property JsonObject power: JsonObject {
                        property string colorMode: "primary"
                    }
                    property JsonObject policies: JsonObject {
                        property string colorMode: "primary"
                    }
                    property string bluetoothDevicesLayout: "expressive"
                    property JsonObject sizes: JsonObject {
                        property int height: 40
                        property int width: 44
                    }
                }
                property JsonObject battery: JsonObject {
                    property string style: "android16"
                    property string showPercentage: "off"
                    property int low: 20
                    property int critical: 5
                    property int full: 101
                    property bool automaticSuspend: true
                    property int suspend: 3
                    property bool notifyCharged: true
                    property bool defaultStateWhenFull: false
                    property int suspendWarningSeconds: 30
                }
                property JsonObject calendar: JsonObject {
                    property string locale: "en-GB"
                    property JsonObject holidays: JsonObject {
                        property bool enable: true
                        property string countryCode: "auto"
                        property bool showInMonthView: true
                    }
                    property JsonObject timetable: JsonObject {
                        property string defaultCalendar: ""
                        property list<string> subscriptions: []
                        property JsonObject imports: JsonObject {
                            property bool enable: false
                            property JsonObject gmailIcs: JsonObject {
                                property bool enable: false
                                property int maxMessages: 25
                                property int scanIntervalMinutes: 60
                            }
                            property JsonObject outlook: JsonObject {
                                property bool enable: false
                                property int syncIntervalMinutes: 60
                                property JsonObject icsAttachments: JsonObject {
                                    property bool enable: false
                                    property int maxMessages: 25
                                    property int scanIntervalMinutes: 60
                                }
                            }
                        }
                        property bool sportsEvents: false
                        property int upcomingHorizonDays: 14
                        property bool proximityColorGradient: false
                        property JsonObject moonPhases: JsonObject {
                            property bool enable: false
                        }
                        property JsonObject birthdays: JsonObject {
                            property bool enable: false
                        }
                        property JsonObject googleColors: JsonObject {
                            property bool enable: false
                            property int refreshHours: 6
                        }
                        property JsonObject notifications: JsonObject {
                            property bool enable: true
                            property list<string> offsets: ["-15m"]
                            property bool dailySummary: false
                            property string dailySummaryTime: "08:00"
                            property bool notifyAllDay: true
                            property bool sound: false
                        }
                    }
                }
                property JsonObject cheatsheet: JsonObject {
                    property bool keepLastTabLoaded: false
                    property string superKey: ""
                    property bool useMacSymbol: false
                    property bool splitButtons: false
                    property bool useMouseSymbol: false
                    property bool useFnSymbol: false
                    property bool filterUnbinds: true
                    property bool enableGmail: true
                    property bool enableTimetable: true
                    property bool timetableTodayFirst: false
                    property bool enablePeriodicTable: false
                    property bool enableAminoAcids: false
                    property string aminoAcidScheme: "seven"
                    property bool enableCommands: true
                    property bool commandsTagsSidebar: false
                    property bool enableWorkspaceProfiles: false
                    property bool enableTypingTest: true
                    property bool enableDevTools: false
                    property bool enableFootball: false
                    property JsonObject football: JsonObject {
                        property list<string> leagues: ["eng.1", "esp.1", "ita.1", "ger.1", "fra.1", "bra.1", "uefa.champions", "conmebol.libertadores"]
                        property list<var> favoriteTeams: []
                        property int refreshInterval: 30
                    }
                    property JsonObject fontSize: JsonObject {
                        property int key: 0
                        property int comment: 0
                    }
                }
                property JsonObject conflictKiller: JsonObject {
                    property bool autoKillNotificationDaemons: false
                    property bool autoKillTrays: false
                }
                property JsonObject crosshair: JsonObject {
                    property string code: "0;P;d;1;0l;10;0o;2;1b;0"
                    property bool autoPin: false
                }
                property JsonObject dictation: JsonObject {
                    property bool enabled: false
                    property string quality: "fast"
                    property string language: "en"
                    property bool translateToEnglish: false
                    property string outputMode: "paste"
                    property bool pauseMedia: true
                    property bool soundFeedback: false
                    property int maxDurationSecs: 60
                    property int threads: 0
                    property string punctuationHint: ""
                    property int typeDelayMs: 5
                    property bool notifyOnTranscription: true
                    property bool showIndicator: true
                    property bool alwaysShowIndicator: false
                    property bool showInIsland: true
                }
                property JsonObject dock: JsonObject {
                    property bool enable: false
                    property bool smartGrouping: false
                    property bool isolateMonitors: false
                    property bool showOnlyOnFocusedMonitor: false
                    property string monitor: ""
                    property bool lockReorder: false
                    property bool monochromeIcons: false
                    property bool dimInactiveIcons: false
                    property real iconSpacing: -1
                    property real dockRadius: -1
                    property real widgetRadius: -1
                    property bool enableMagnification: false
                    property real magnificationScale: 1.5
                    property real magnificationInfluenceRadius: 2.35
                    property string magnificationCurve: "cosine"
                    property string magnificationMotion: "balanced"
                    property bool magnificationDynamicSpacing: true
                    property string dockStyle: "floating"
                    property bool islandsStyle: false
                    property real islandSpacing: 8
                    property bool enableAppGroups: true
                    property bool autoOverflowGroup: true
                    property bool enableShapeMask: true
                    property string shapeMask: "Circle"
                    property string runningIndicatorStyle: "dot"
                    property int runningIndicatorLength: 10
                    property int runningIndicatorThickness: 3
                    property int runningIndicatorMaxVisible: 5
                    property bool runningIndicatorScaleWithDock: true
                    property bool runningIndicatorNeutralColor: false
                    property real height: 56
                    property real hoverRegionHeight: 2
                    property bool pinnedOnStartup: false
                    property bool enablePreview: true
                    property bool enableAppTooltip: false
                    property bool hoverToReveal: true
                    property bool blockHoverInFullscreen: true
                    property bool enableMediaWidget: false
                    property bool mediaSquare: false
                    property bool enableWeatherWidget: false
                    property bool enableSportsWidget: false
                    property bool enableLivePreviewWidget: false
                    property bool enableTasksWidget: false
                    property bool enableWidgetStack: false
                    property list<string> widgetStackItems: ["media", "weather", "tasks"]
                    property JsonObject overviewButton: JsonObject {
                        property string iconFile: ""
                        property string symbol: ""
                        property bool iconTint: true
                        property string shape: "SoftBurst"
                        property bool alwaysShowShape: false
                    }
                    property list<var> utilityWidgets: []
                    property JsonObject utilities: JsonObject {
                        property JsonObject stopwatch: JsonObject {
                            property bool clickToggles: true
                        }
                        property JsonObject timer: JsonObject {
                            property bool clickPauses: true
                        }
                        property JsonObject pomodoro: JsonObject {
                            property bool clickToggles: true
                        }
                        property JsonObject aiUsage: JsonObject {
                            property string provider: "claude"
                            property string squareWindow: "long"
                        }
                        property JsonObject files: JsonObject {
                            property string folder: ""
                        }
                        property JsonObject screenshots: JsonObject {
                            property string folder: ""
                        }
                        property JsonObject shelf: JsonObject {
                            property bool removeAfterDrag: false
                            property bool phoneRecents: true
                        }
                        property JsonObject search: JsonObject {
                            property string squareShape: "Cookie9Sided"
                            property bool background: true
                        }
                        property JsonObject favorites: JsonObject {
                            property list<var> sites: []
                        }
                        property JsonObject water: JsonObject {
                            property int glassMl: 250
                        }
                        property JsonObject tools: JsonObject {
                            property list<string> shown: ["screenSnip", "screenRecord", "colorPicker", "wallpaper", "darkMode"]
                        }
                        property JsonObject converter: JsonObject {
                            property string category: "length"
                            property string from: "cm"
                            property string to: "in"
                        }
                        property JsonObject send: JsonObject {
                            property string backend: "kdeconnect"
                            property string kdeDevice: ""
                            property string localsendAlias: ""
                            property string localsendIp: ""
                        }
                    }
                    property string livePreviewAppId: ""
                    property int livePreviewSlots: 2
                    property bool livePreviewPaintCursor: false
                    property string livePreviewCaptureMode: "visible"
                    property bool livePreviewFollowActiveWindow: true
                    property bool showPhoneButton: false
                    property bool showDividers: true
                    property bool showOverviewButton: true
                    property bool showPinButton: true
                    property bool showTrashButton: false
                    property bool showNotificationBadges: true
                    property bool switchPresetsOnScroll: true
                    property string launchAnimation: "bounce"
                    property string notificationAnimation: "bounce"
                    property string position: "auto"
                    property list<string> pinnedApps: ["org.kde.dolphin", "kitty"]
                    property list<string> ignoredAppRegexes: []
                    property list<string> pinnedFiles: []
                    property list<var> appGroups: []
                    property list<string> manualOrder: []
                    property list<string> order: ["pin", "app:org.kde.dolphin", "app:kitty", "runningApps", "media", "weather", "sports", "livePreview", "phone", "trash", "overview"]
                }
                property JsonObject dockToPanel: JsonObject {
                    property int iconSize: 25
                    property int buttonSpacing: 2
                    property bool enableWorkspaceScroll: false
                    property bool alignToWorkspace: false
                    property bool enableTooltip: false
                    property bool enablePreview: false
                    property bool enableMacOsMagnification: false
                    property real macOsMagnificationScale: 1.6
                    property bool isolateMonitors: false
                }
                property JsonObject hyprland: JsonObject {
                    property string defaultHyprlandLayout: "default"
                    property bool advancedSettings: false
                }
                property JsonObject idle: JsonObject {
                    property string persistInhibit: "session"
                    property list<int> quickDurations: [15, 30, 60, 120]
                    property bool notifyOnExpiry: true
                    property int warnLeadSec: 60
                    property int extendMinutes: 15
                }
                property JsonObject interactions: JsonObject {
                    property JsonObject scrolling: JsonObject {
                        property bool fasterTouchpadScroll: false
                        property int mouseScrollDeltaThreshold: 120
                        property int mouseScrollFactor: 120
                        property int touchpadScrollFactor: 450
                        property bool touchpadKinetic: true
                        property bool uniformMouseWheel: false
                    }
                    property bool desktopDoubleClick: true
                    property JsonObject deadPixelWorkaround: JsonObject {
                        property bool enable: false
                    }
                    property JsonObject touchGestures: JsonObject {
                        property bool enable: true
                        property bool visualFeedback: true
                        property string deviceId: "auto"
                        property string targetMonitor: "auto"
                        property string transform: "auto"
                        property bool includeStylus: false
                        property int edgeWidth: 24
                        property int cornerSize: 72
                        property int minDistance: 44
                        property int commitDistance: 110
                        property int velocityThreshold: 650
                        property int directionTolerance: 35
                        property int cooldownMs: 250
                        property bool disableInFullscreen: false
                        property bool disableInMediaMode: true
                        property JsonObject multiFinger: JsonObject {
                            property bool enable: true
                            property int fingers: 3
                            property int distance: 90
                            property string swipeLeft: "workspaceNext"
                            property string swipeRight: "workspacePrev"
                            property string swipeUp: "appDrawer"
                            property string swipeDown: "sidebarRight"
                        }
                        property JsonObject bindings: JsonObject {
                            property string leftEdge: "sidebarLeft"
                            property string rightEdge: "sidebarRight"
                            property string topEdge: "cheatsheet"
                            property string bottomEdge: "overview"
                            property string topLeftCorner: "none"
                            property string topRightCorner: "none"
                            property string bottomLeftCorner: "none"
                            property string bottomRightCorner: "osk"
                        }
                    }
                    property JsonObject touchpadGestures: JsonObject {
                        property bool enable: true
                        property list<var> bindings: [
                        { "fingers": 4, "direction": "swipe", "kind": "hyprland", "action": "move" },
                        { "fingers": 4, "direction": "pinch", "kind": "hyprland", "action": "float" },
                        { "fingers": 3, "direction": "horizontal", "kind": "hyprland", "action": "workspace" },
                        { "fingers": 3, "direction": "up", "kind": "lua", "action": "scratchpadUp" },
                        { "fingers": 3, "direction": "down", "kind": "lua", "action": "scratchpadDown" }
                    ]
                        property int trackedDistance: 280
                    }
                    property JsonObject tabletButtons: JsonObject {
                        property bool enable: false
                        property list<string> aux: []
                        property list<string> pen: []
                        property int scrollStep: 1
                        property real dragSpeed: 1.0
                        property bool invertDrag: false
                    }
                }
                property JsonObject language: JsonObject {
                    property string ui: "en_US"
                    property string aiModel: "gemini-3.8-flash"
                    property JsonObject translator: JsonObject {
                        property string engine: "auto"
                        property string targetLanguage: "auto"
                        property string sourceLanguage: "auto"
                        property string defaultTargetLanguage: "auto"
                        property string defaultSourceLanguage: "auto"
                    }
                }
                property JsonObject userProfile: JsonObject {
                    property string imageStyle: "initial"
                    property string imagePath: ""
                    property string customName: ""
                    property string customGreeting: ""
                    property string customBio: ""
                    property string avatarShape: "Cookie9Sided"
                    property string avatarColor: "primary"
                }
                property JsonObject launcher: JsonObject {
                    property list<string> pinnedApps: ["org.kde.dolphin", "kitty", "cmake-gui"]
                    property JsonObject typeToSearch: JsonObject {
                        property bool enable: false
                        property string trigger: "emptyWorkspace"
                        property string keys: "all"
                    }
                }
                property JsonObject light: JsonObject {
                    property JsonObject darkMode: JsonObject {
                        property bool automatic: false
                        property string from: "18:00"
                        property string to: "06:00"
                    }
                    property JsonObject night: JsonObject {
                        property bool automatic: true
                        property string from: "19:00"
                        property string to: "06:30"
                        property int colorTemperature: 5000
                        property string persistManual: "always"
                    }
                    property JsonObject gamma: JsonObject {
                        property bool dimBelowMinimum: true
                    }
                    property JsonObject antiFlashbang: JsonObject {
                        property bool enable: false
                    }
                    property JsonObject keyboardBacklight: JsonObject {
                        property bool autoOff: false
                        property int timeout: 15
                    }
                }
                property JsonObject lock: JsonObject {
                    property bool useHyprlock: false
                    property bool launchOnStartup: false
                    property JsonObject blur: JsonObject {
                        property bool enable: true
                        property real radius: 45
                        property real extraZoom: 1
                    }
                    property JsonObject desaturate: JsonObject {
                        property bool enable: true
                        property real amount: 0.25
                    }
                    property JsonObject colorWash: JsonObject {
                        property bool enable: false
                        property real amount: 0.5
                    }
                    property JsonObject vignette: JsonObject {
                        property bool enable: true
                        property real amount: 0.3
                    }
                    property real centerSpacing: 20
                    property string centerAlignment: "horizontal"
                    property bool showLockedText: true
                    property JsonObject security: JsonObject {
                        property bool unlockKeyring: true
                        property bool requirePasswordToPower: false
                        property JsonObject fingerprint: JsonObject {
                            property bool enable: true
                            property bool showIndicator: true
                            property list<var> labels: []
                        }
                    }
                    property JsonObject touchKeyboard: JsonObject {
                        property string show: "auto"
                        property string mode: "text"
                    }
                    property bool materialShapeChars: true
                    property bool rippleEffect: true
                    property bool nowPlaying: true
                    property bool sports: true
                    property JsonObject islands: JsonObject {
                        property list<string> main: ["fingerprint", "password", "confirm"]
                        property list<string> left: ["battery", "capsLock", "alarm", "weather", "keyboardLayout", "keepAwake", "mode"]
                        property list<string> right: ["sleep", "power", "reboot"]
                        property list<string> hidden: []
                    }
                    property bool showAlarm: true
                    property bool showWeather: true
                    property JsonObject zoomAnimation: JsonObject {
                        property bool enabled: true
                        property string style: "default"
                    }
                    property JsonObject notifications: JsonObject {
                        property bool enable: true
                        property string position: "top_right"
                        property string privacy: "redacted"
                        property bool onlySinceLock: true
                        property int maxShown: 5
                        property int zoomPercent: 100
                        property string defaultPolicy: "show"
                        property list<string> alwaysShowApps: []
                        property list<string> neverShowApps: []
                        property JsonObject filters: JsonObject {
                            property bool skipTransient: true
                            property bool skipLowUrgency: false
                            property string criticalOverride: "full"
                        }
                    }
                }
                property JsonObject media: JsonObject {
                    property bool filterDuplicatePlayers: true
                    property string priorityPlayer: ""
                    property bool preferMusicPlayers: false
                    property bool dynamicAlbumColors: true
                    property bool albumArtBlurAnimations: true
                }
                property JsonObject networking: JsonObject {
                    property string userAgent: "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36"
                }
                property JsonObject notifications: JsonObject {
                    property int timeout: 7000
                    property string position: "top_right"
                    property int zoomPercent: 100
                    property bool autoDndFullscreen: true
                    property JsonObject monitor: JsonObject {
                        property bool enable: false
                        property string name: ""
                    }
                }
                property JsonObject oledSaver: JsonObject {
                    property bool enable: false
                    property bool antiBurnIn: false
                    property int cursorHideDelay: 5
                    property int lockTimeout: 10
                    property string clockStyle: "widgets"
                }
                property JsonObject osd: JsonObject {
                    property bool enable: true
                    property string style: "default"
                    property string position: "right"
                    property int height: 500
                    property int timeout: 3000
                    property bool showValues: true
                    property bool hideWhenFullscreen: true
                    property JsonObject indicators: JsonObject {
                        property bool volume: true
                        property bool brightness: true
                        property bool keyboardBrightness: true
                        property bool playerVolume: true
                        property bool gamma: true
                        property bool microphone: true
                        property bool capsLock: true
                        property bool numLock: true
                        property bool pills: true
                    }
                    property bool brightnessKeysOnly: false
                    property JsonObject material: JsonObject {
                        property bool rotateShape: false
                        property bool minimal: false
                        property bool shapedValues: true
                        property bool circledShapes: true
                    }
                    property JsonObject tuner: JsonObject {
                        property bool toggleRuler: false
                    }
                }
                property JsonObject osk: JsonObject {
                    property string style: "deck"
                    property string layout: "auto"
                    property int heightPercent: 35
                    property bool secondaryGlyphs: true
                    property bool pinnedOnStartup: false
                    property bool split: false
                    property JsonObject autoShow: JsonObject {
                        property bool enable: true
                        property bool allowTouch: true
                        property bool allowPen: true
                        property bool allowMouse: false
                        property bool allowMouseInDesktop: false
                        property int touchWindowMs: 1200
                        property bool hideOnPhysicalKey: true
                        property bool hideOnTouchOutside: true
                    }
                }
                property JsonObject notes: JsonObject {
                    property bool enable: true
                    property string defaultPaper: "plain"
                    property int paperStrength: 50
                    property int autosaveDelay: 400
                }
                property JsonObject easyEffects: JsonObject {
                    property bool appEnable: true
                    property bool preferFlatpak: false
                    property string startTab: "last"
                    property string cycleScope: "device"
                    property bool osdOnSwitch: true
                    property bool applyDeviceDefaultOnStart: true
                    property bool applyDeviceDefaultOnSwitch: true
                    property bool liveApply: true
                    property JsonObject hero: JsonObject {
                        property bool topography: true
                        property bool topographyReactive: true
                        property int topographyStrength: 100
                        property string art: "shape"
                        property bool showDevice: true
                        property bool showState: true
                        property bool showDefault: true
                        property bool showWave: true
                        property bool showCaption: true
                        property bool showName: true
                        property bool showEffects: true
                        property bool showButtons: true
                    }
                    property JsonObject widget: JsonObject {
                        property string pipeline: "output"
                        property bool topography: true
                        property bool topographyReactive: true
                        property bool pauseOnWindows: true
                        property int topographyStrength: 100
                        property string art: "shape"
                        property bool showDevice: true
                        property bool showState: true
                        property bool showDefault: true
                        property bool showWave: true
                        property bool showCaption: true
                        property bool showName: true
                        property bool showEffects: true
                        property bool showButtons: true
                    }
                }
                property JsonObject liveDraw: JsonObject {
                    property bool enable: true
                    property int mouseSmoothing: 60
                    property string sheetMode: "workspace"
                    property bool nativeCursor: false
                    property string boardPattern: "grid"
                    property string boardLight: "#f7f6f2"
                    property string boardDark: "#1f2124"
                }
                property JsonObject clockApp: JsonObject {
                    property bool enable: true
                    property string startTab: "last"
                    property bool showTimetableEvents: true
                    property int timetableLeadMinutes: 15
                    property int timetableLookaheadDays: 2
                    property bool analogWorldClock: true
                    property bool showSecondsInApp: true
                    property JsonObject bedtime: JsonObject {
                        property bool enable: false
                        property string time: "23:30"
                        property list<var> days: [true, true, true, true, true, true, true]
                        property int windDownMinutes: 30
                        property int remindEveryMinutes: 15
                        property int nightEndsHour: 5
                        property bool intrusive: false
                        property int snoozeMinutes: 5
                        property int maxSnoozes: 3
                        property int shutdownGraceSeconds: 30
                    }
                    property JsonObject phoneAlarm: JsonObject {
                        property bool enable: true
                        property int pollMinutes: 10
                        property list<string> clockApps: ["Clock", "Relógio", "Alarm", "Alarme", "com.google.android.deskclock", "com.sec.android.app.clockpackage"]
                        property list<string> ignorePackages: ["com.samsung.android.app.routines"]
                    }
                    property JsonObject reminders: JsonObject {
                        property string defaultAlert: "light"
                        property string allDayTime: "09:00"
                        property int snoozeMinutes: 5
                        property int autoSilenceMinutes: 1
                        property int catchUpMinutes: 10
                        property bool wakeFromSuspend: true
                        property string alertBackgroundColor: ""
                        property string alertBackgroundImage: ""
                        property bool alertSound: true
                        property int autoDeleteCompletedDays: 0
                        property int trashDays: 30
                        property string sortBy: "alertTime"
                        property bool pinImportant: true
                        property bool showCompleted: false
                        property string view: "card"
                        property bool categoriesExpanded: true
                        property bool showTemplates: true
                        property string defaultCategory: "default"
                        property bool showInTimetable: true
                        property JsonObject todoSync: JsonObject {
                            property bool enable: false
                            property int intervalMinutes: 15
                        }
                    }
                }
                property JsonObject health: JsonObject {
                    property bool enable: true
                    property JsonObject alerts: JsonObject {
                        property bool island: true
                        property bool notifyFallback: true
                        property bool holdInFullscreen: true
                        property int maxPer10Min: 3
                    }
                    property JsonObject sources: JsonObject {
                        property bool units: true
                        property bool userUnits: true
                        property bool appLaunches: true
                        property bool crashes: true
                        property bool journal: true
                        property bool drives: true
                        property bool filesystems: true
                        property bool firmware: true
                        property bool packages: true
                        property bool pressure: true
                        property bool thermals: true
                        property bool timesync: true
                        property bool rebuild: true
                        property bool shell: true
                        property bool boot: true
                        property bool hardware: true
                        property bool shellLog: false
                    }
                    property JsonObject noise: JsonObject {
                        property int knownAfterBoots: 3
                        property int ofLastBoots: 5
                        property int quietDaysForNew: 14
                    }
                    property JsonObject thresholds: JsonObject {
                        property int diskWarnPercent: 90
                        property int diskCritPercent: 97
                        property int psiMemPercent: 10
                        property int restartLoop: 5
                        property int shellMemoryMb: 1200
                        property int batteryWearPercent: 80
                    }
                    property JsonObject assistant: JsonObject {
                        property bool enable: true
                        property bool redact: true
                    }
                    property int historyDays: 30
                    property JsonObject guard: JsonObject {
                        property bool enable: true
                        property bool openTerminal: true
                    }
                }
                property JsonObject overlay: JsonObject {
                    property bool openingZoomAnimation: true
                    property bool darkenScreen: true
                    property real clickthroughOpacity: 0.8
                    property list<string> buttons: ["crosshair", "recorder", "media", "volumeMixer", "resources", "discordVoice", "perfMonitor"]
                    property JsonObject floatingImage: JsonObject {
                        property string imageSource: ""
                        property real scale: 0.5
                    }
                    property JsonObject media: JsonObject {
                        property int backgroundOpacityPercentage: 100
                        property bool useGradientMask: true
                        property bool showSlider: true
                        property int lyricSize: 0
                    }
                    property JsonObject discordVoice: JsonObject {
                        property int maxAvatars: 8
                        property int avatarSize: 52
                        property string participantBackground: "name"
                        property real participantBackgroundOpacity: 0.72
                        property string layoutMode: "column"
                        property bool blurEnabled: true
                        property bool autoResize: true
                        property bool speakingPulseContinuous: true
                        property bool joinLeaveNotices: true
                        property bool pttIndicator: true
                        property bool messageNotices: true
                        property bool messagePreview: true
                        property bool autoPin: false
                    }
                    property JsonObject perfMonitor: JsonObject {
                        property bool gamesAutoWired: false
                        property bool autoPin: false
                        property string style: "bars"
                        property string palette: "accent"
                        property bool fpsOnly: false
                        property string title: ""
                        property string footerText: ""
                        property string cpuName: ""
                        property string gpuName: ""
                        property string gpuDevice: "auto"
                        property bool uppercase: true
                        property bool showIcons: false
                        property real scale: 1.0
                        property int width: 280
                        property real backgroundOpacity: 0.55
                        property bool blur: false
                        property string anchor: "topLeft"
                        property int snapMargin: 16
                        property int updateInterval: 1000
                        property int statsWindow: 30
                        property int fpsTarget: 60
                        property bool colorCodeFps: true
                        property int hotTemp: 85
                        property bool showFps: true
                        property bool showFpsAverage: true
                        property bool showFpsLow1: true
                        property bool showFpsLow01: false
                        property bool showFrametime: true
                        property bool showFrametimeGraph: true
                        property bool showCpu: true
                        property bool showCpuUsage: true
                        property bool showCpuTemp: true
                        property bool showCpuClock: true
                        property bool showCpuPower: true
                        property bool showRam: true
                        property bool showSwap: false
                        property bool showGpu: true
                        property bool showGpuUsage: true
                        property bool showGpuTemp: true
                        property bool showGpuClock: true
                        property bool showGpuMemClock: false
                        property bool showGpuPower: true
                        property bool showGpuFan: false
                        property bool showVram: true
                        property bool showBattery: true
                        property bool showBatteryEnergy: true
                        property bool showBatteryPower: false
                        property bool showBatteryTime: false
                        property bool showDetails: true
                        property bool showProcess: true
                        property bool showResolution: true
                        property bool showDriver: true
                        property bool showSessionTime: true
                        property bool showClock: false
                        property bool showStutter: true
                        property bool showFpsCap: true
                        property bool showPowerProfile: true
                        property bool showGameMode: true
                        property bool showNetwork: false
                        property bool showNetJitter: false
                        property bool showNetLoss: false
                        property bool showNetDown: true
                        property bool showNetUp: true
                        property string pingTarget: ""
                        property bool monoNumbers: true
                        property int mangohudLogInterval: 100
                        property bool mangohudHideHud: true
                    }
                }
                property JsonObject windowSwitcher: JsonObject {
                    property bool enable: true
                    property bool includeOtherWorkspaces: true
                    property bool currentMonitorOnly: false
                    property bool showThumbnails: true
                    property int peekDelayMs: 600
                    property bool peekWholeWorkspace: false
                    property bool showKeyHints: true
                    property bool searchAnywhere: false
                }
                property JsonObject reopenClosedWindow: JsonObject {
                    property bool enable: true
                    property int depth: 10
                    property int minLifetimeMs: 1500
                    property list<string> ignoredClasses: ["org.quickshell", "quickshell", "xdg-desktop-portal-gtk", "org.freedesktop.impl.portal.desktop.kde", "org.kde.polkit-kde-authentication-agent-1", "hyprpolkitagent", "hyprland-share-picker", "pinentry-qt", "gcr-prompter"]
                }
                property JsonObject overview: JsonObject {
                    property bool enable: true
                    property bool useAppDrawer: false
                    property bool showWorkspacesOverview: false
                    property bool showWindowPreviews: true
                    property bool enableManualScale: false
                    property real autoScaleFactor: 1.0
                    property real scale: 0.18
                    property string animationStyle: "zoom"
                    property bool enableCascadeAnimation: true
                    property real rows: 2
                    property real columns: 5
                    property bool orderRightLeft: false
                    property bool orderBottomUp: false
                    property bool showIcons: true
                    property bool centerIcons: true
                    property string cardDesign: "classic"
                    property bool showOpeningAnimation: true
                    property bool useWorkspaceMap: false
                    property JsonObject scrollingStyle: JsonObject {
                        property string zoomStyle: "out"
                    }
                }
                property JsonObject contextMenu: JsonObject {
                    property string style: "comfortable"
                    property string submenus: "inline"
                    property real scale: 1.0
                    property list<var> layouts: []
                    property list<var> customEntries: []
                }
                property JsonObject regionSelector: JsonObject {
                    property bool showOnlyOnFocusedMonitor: false
                    property bool enableOverlay: true
                    property bool copyNotification: false
                    property JsonObject targetRegions: JsonObject {
                        property bool windows: true
                        property bool layers: true
                        property bool content: true
                        property bool showLabel: false
                        property real opacity: 0.3
                        property real contentRegionOpacity: 0.8
                        property int selectionPadding: 5
                    }
                    property JsonObject rect: JsonObject {
                        property bool showAimLines: false
                    }
                    property JsonObject circle: JsonObject {
                        property int strokeWidth: 6
                        property int padding: 10
                    }
                    property JsonObject annotation: JsonObject {
                        property bool useSatty: false
                        property bool enableInlineEditor: true
                        property real fillOpacity: 0.25
                        property real highlighterOpacity: 0.4
                        property int badgeStartNumber: 1
                        property int blurStrength: 24
                    }
                }
                property JsonObject resources: JsonObject {
                    property int updateInterval: 3000
                    property int historyLength: 60
                    property int diskInterval: 30000
                    property int gpuInterval: 3000
                    property string gpuPreference: "auto"
                    property string diskMount: "/"
                    property bool enableDocker: true
                }
                property JsonObject lyricsService: JsonObject {
                    property bool enable: true
                    property bool enableGenius: true
                    property bool enableLrclib: true
                    property bool enableBetterlyrics: true
                    property bool enableYtmusic: true
                    property bool enableLrcmux: true
                    property bool enableNetease: true
                    property string lyricsProvider: "auto"
                }
                property JsonObject tray: JsonObject {
                    property bool monochromeIcons: true
                    property bool showItemId: false
                    property bool invertPinnedItems: false
                    property list<var> pinnedItems: ["Fcitx"]
                    property bool filterPassive: false
                }
                property JsonObject update: JsonObject {
                    property bool replaceHyprConfig: true
                    property string autoCheckInterval: "daily"
                    property real lastAutoCheck: 0
                    property bool aiSummary: false
                    property int aiSummaryMinCommits: 10
                }
                property JsonObject musicRecognition: JsonObject {
                    property int timeout: 16
                    property int interval: 4
                }
                property JsonObject search: JsonObject {
                    property bool enableSystemControls: true
                    property bool enableMathPreview: true
                    property bool showSettings: false
                    property bool alwaysListApps: false
                    property int nonAppResultDelay: 30
                    property string engineBaseUrl: ""
                    property bool openAddress: true
                    property JsonObject engineShortcuts: JsonObject {
                        property bool enable: true
                        property list<var> entries: [
                        { "trigger": "yt", "name": "YouTube", "icon": "smart_display", "url": "https://www.youtube.com/results?search_query=%s" },
                        { "trigger": "gh", "name": "GitHub", "icon": "code", "url": "https://github.com/search?q=%s" },
                        { "trigger": "w", "name": "Wikipedia", "icon": "menu_book", "url": "https://en.wikipedia.org/w/index.php?search=%s" },
                        { "trigger": "wpt", "name": "Wikipédia (pt)", "icon": "menu_book", "url": "https://pt.wikipedia.org/w/index.php?search=%s" },
                        { "trigger": "g", "name": "Google", "icon": "search", "url": "https://www.google.com/search?q=%s" },
                        { "trigger": "ddg", "name": "DuckDuckGo", "icon": "search", "url": "https://duckduckgo.com/?q=%s" },
                        { "trigger": "so", "name": "Stack Overflow", "icon": "forum", "url": "https://stackoverflow.com/search?q=%s" },
                        { "trigger": "mdn", "name": "MDN", "icon": "article", "url": "https://developer.mozilla.org/en-US/search?q=%s" },
                        { "trigger": "maps", "name": "Google Maps", "icon": "map", "url": "https://www.google.com/maps/search/%s" },
                        { "trigger": "r", "name": "Reddit", "icon": "forum", "url": "https://www.reddit.com/search/?q=%s" },
                        { "trigger": "aw", "name": "Arch Wiki", "icon": "menu_book", "url": "https://wiki.archlinux.org/index.php?search=%s" },
                        { "trigger": "nix", "name": "Nix packages", "icon": "inventory_2", "url": "https://search.nixos.org/packages?query=%s" },
                        { "trigger": "npm", "name": "npm", "icon": "deployed_code", "url": "https://www.npmjs.com/search?q=%s" },
                        { "trigger": "imdb", "name": "IMDb", "icon": "movie", "url": "https://www.imdb.com/find/?q=%s" }
                    ]
                    }
                    property list<string> excludedSites: []
                    property bool sloppy: false
                    property bool levenshtein: false
                    property bool frecency: true
                    property real fuzzyThreshold: 0.35
                    property real fuzzyRelativeCutoff: 0.35
                    property JsonObject bestMatch: JsonObject {
                        property bool enable: false
                        property int secondaryActions: 4
                        property bool uniformList: true
                    }
                    property JsonObject typoTolerance: JsonObject {
                        property bool enable: true
                        property real threshold: 0.30
                        property int maxResults: 8
                        property bool keyboardLayouts: true
                    }
                    property JsonObject browserSites: JsonObject {
                        property bool enable: true
                        property string profilePath: ""
                        property int maxIndexedSites: 300
                        property int maxResults: 6
                        property bool includeHistory: true
                        property bool focusOpenTabs: true
                        property bool useLocalFavicons: true
                        property bool allowRemoteFavicons: false
                        property int refreshMinutes: 10
                    }
                    property JsonObject webSuggestions: JsonObject {
                        property bool enable: true
                        property string customUrl: ""
                        property int maxResults: 5
                        property int minChars: 2
                        property int debounceMs: 220
                        property bool onlyWithoutLocalMatch: true
                    }
                    property list<var> aliases: []
                    property list<var> sectionOrder: [
                    {
                        "id": "suggested"
                    },
                    {
                        "id": "aliases"
                    },
                    {
                        "id": "media"
                    },
                    {
                        "id": "best"
                    },
                    {
                        "id": "apps"
                    },
                    {
                        "id": "tools"
                    },
                    {
                        "id": "sites"
                    },
                    {
                        "id": "controls"
                    },
                    {
                        "id": "actions"
                    },
                    {
                        "id": "quicklinks"
                    },
                    {
                        "id": "textSnippets"
                    },
                    {
                        "id": "other"
                    },
                    {
                        "id": "settings"
                    },
                    {
                        "id": "files"
                    },
                    {
                        "id": "continue"
                    }
                ]
                    property string fileSearchDirectory: "/home"
                    property bool blurFileSearchResultPreviews: false
                    property JsonObject fileSearch: JsonObject {
                        property bool inlineResults: true
                        property int minimumQueryLength: 3
                        property int maxResults: 8
                        property int maxDepth: 0
                        property int threads: 4
                        property bool includeHidden: false
                        property list<string> excludedDirectories: ["node_modules", ".git", ".cache", ".venv", "__pycache__", ".cargo", ".rustup", ".npm", ".local/share/Trash"]
                    }
                    property JsonObject fileContent: JsonObject {
                        property int maxResults: 40
                        property int maxFileSizeMb: 8
                        property int minimumQueryLength: 3
                    }
                    property JsonObject calculator: JsonObject {
                        property bool updateExchangeRates: true
                        property int historyMaxItems: 30
                    }
                    property JsonObject fileBrowser: JsonObject {
                        property int panelWidth: 1120
                        property int panelBodyHeight: 620
                    }
                    property JsonObject prefix: JsonObject {
                        property bool showDefaultActionsWithoutPrefix: true
                        property string action: "/"
                        property string app: ">"
                        property string bluetooth: "<"
                        property string clipboard: ";"
                        property string fileSearch: ","
                        property string fileContent: "'"
                        property string emojis: ":"
                        property string math: "="
                        property string shellCommand: "$"
                        property string webSearch: "?"
                        property string windowSearch: "#"
                        property string fileBrowser: "~"
                        property string translator: "@"
                        property string mediaDownloader: "!"
                        property string materialSymbols: "*"
                        property string typingTest: "^"
                        property string speedTest: "%"
                        property string ai: "&"
                    }
                    property JsonObject typingTest: JsonObject {
                        property string language: "english_1k"
                        property string wordlistSize: "standard"
                        property string mode: "time"
                        property bool zenGuided: false
                        property int time: 30
                        property int words: 50
                        property bool punctuation: false
                        property bool numbers: false
                        property bool showLiveWpm: false
                        property bool showLiveAccuracy: false
                        property bool smoothCaret: true
                        property int fontSize: 26
                        property int visibleLines: 3
                        property string caretStyle: "line"
                        property bool highlightCurrentWord: false
                        property bool blindMode: false
                        property bool quickRestart: false
                        property bool finishOnLastWord: true
                        property JsonObject keyboard: JsonObject {
                            property bool enable: true
                            property string layout: "qwerty"
                            property bool highlightNextKey: true
                            property bool fingerGuide: false
                            property list<string> fingerAssignments: []
                        }
                        property JsonObject sounds: JsonObject {
                            property bool enable: true
                            property string theme: "click1"
                            property string errorTheme: "error1"
                            property int volume: 55
                            property bool errorSound: true
                        }
                        property JsonObject history: JsonObject {
                            property bool enable: true
                            property int maxEntries: 100
                        }
                    }
                    property JsonObject ai: JsonObject {
                        property string trigger: "suggest"
                    }
                    property JsonObject speedTest: JsonObject {
                        property int duration: 10
                        property string mode: "both"
                        property string unit: "mbps"
                    }
                    property JsonObject modules: JsonObject {
                        property bool clipboard: true
                        property bool bluetooth: true
                        property bool translator: true
                        property bool mediaDownloader: true
                        property bool materialSymbols: true
                        property JsonObject typingTest: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject speedTest: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject emojis: JsonObject {
                            property bool enable: true
                            property string skinTone: "none"
                            property int gridColumns: 8
                            property bool showRecents: true
                            property string defaultCategory: "all"
                        }
                        property bool windowSearch: true
                        property bool fileBrowser: true
                        property bool fileSearch: true
                        property bool fileContent: true
                        property JsonObject phoneShare: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject gifs: JsonObject {
                            property bool enable: true
                            property string contentFilter: "medium"
                            property int columns: 4
                            property int perPage: 30
                        }
                        property JsonObject grammar: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject fonts: JsonObject {
                            property bool enable: true
                            property string sampleText: "The quick brown fox jumps over the lazy dog 0123456789"
                        }
                        property JsonObject dictionary: JsonObject {
                            property bool enable: true
                            property string language: "auto"
                        }
                        property bool math: true
                        property bool webSearch: true
                        property bool shellCommand: true
                        property bool systemControls: true
                        property bool shellActions: true
                        property JsonObject calendar: JsonObject {
                            property bool enable: false
                            property string source: "khal"
                            property int lookaheadDays: 14
                            property bool showDeclined: false
                            property bool allowCreate: true
                            property string defaultCalendarId: ""
                            property int defaultDurationMin: 30
                            property list<string> hiddenCalendars: []
                        }
                        property JsonObject tasks: JsonObject {
                            property bool enable: true
                            property bool showCompleted: false
                            property bool allowCreate: true
                            property string defaultList: ""
                            property int lookaheadDays: 7
                        }
                        property JsonObject timers: JsonObject {
                            property bool enable: true
                            property bool showPomodoro: true
                            property bool showStopwatch: true
                            property bool showAlarms: true
                            property list<int> quickPresets: [5, 10, 15, 25, 45, 60]
                        }
                        property JsonObject quicklinks: JsonObject {
                            property bool enable: true
                            property list<var> links: []
                            property bool copyOnEnter: false
                            property bool fetchFavicons: true
                        }
                        property JsonObject windowManagement: JsonObject {
                            property bool enable: true
                            property bool showTilingPresets: true
                            property bool showWorkspaceMoves: true
                            property bool showMonitorMoves: true
                            property int columns: 3
                        }
                        property JsonObject screenshots: JsonObject {
                            property bool enable: true
                            property int maxItems: 60
                            property bool blurPreviews: false
                        }
                        property JsonObject settingsToggles: JsonObject {
                            property bool enable: true
                            property bool showPages: true
                            property int maxInlineResults: 0
                        }
                        property JsonObject quickToggles: JsonObject {
                            property bool enable: true
                            property list<string> hidden: []
                        }
                        property JsonObject keybinds: JsonObject {
                            property bool enable: true
                            property bool includeUserBinds: true
                            property bool includeDefaultBinds: true
                        }
                        property JsonObject cheatsheet: JsonObject {
                            property bool enable: true
                            property bool commandsPanel: true
                            property bool gmailPanel: true
                        }
                        property JsonObject sports: JsonObject {
                            property bool enable: false
                            property int lookaheadHours: 72
                            property list<string> leagues: []
                        }
                        property JsonObject snippets: JsonObject {
                            property bool enable: true
                            property list<var> items: []
                        }
                        property JsonObject notes: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject processes: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject converter: JsonObject {
                            property bool enable: true
                            property string baseCurrency: "BRL"
                        }
                        property JsonObject tools: JsonObject {
                            property bool enable: true
                        }
                        property JsonObject generators: JsonObject {
                            property bool enable: true
                        }
                    }
                    property JsonObject frecencyData: JsonObject {
                        property bool trackApps: true
                        property bool trackPanels: true
                        property bool trackActions: true
                    }
                    property JsonObject favorites: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject resultKeybinds: JsonObject {
                        property bool enable: true
                    }
                    property JsonObject fallbacks: JsonObject {
                        property bool enable: true
                        property list<string> actions: ["ai", "web", "tasks", "calendar"]
                    }
                    property JsonObject history: JsonObject {
                        property bool enable: true
                        property int maxItems: 50
                    }
                    property list<var> keybindings: [
                    {
                        actionId: "actions",
                        shortcut: "Ctrl+K"
                    },
                    {
                        actionId: "favorite",
                        shortcut: "Ctrl+P"
                    },
                    {
                        actionId: "historyPrevious",
                        shortcut: "Up"
                    },
                    {
                        actionId: "historyNext",
                        shortcut: "Down"
                    },
                    {
                        actionId: "secondary",
                        shortcut: "Ctrl+Enter"
                    },
                    {
                        actionId: "copy",
                        shortcut: "Ctrl+C"
                    },
                    {
                        actionId: "save",
                        shortcut: "Ctrl+S"
                    },
                    {
                        actionId: "edit",
                        shortcut: "Ctrl+E"
                    },
                    {
                        actionId: "ocr",
                        shortcut: "Ctrl+O"
                    },
                    {
                        actionId: "create",
                        shortcut: "Ctrl+N"
                    },
                    {
                        actionId: "copyDispatch",
                        shortcut: "Ctrl+Shift+K"
                    },
                    {
                        actionId: "delete",
                        shortcut: "Shift+Delete"
                    },
                    {
                        actionId: "section",
                        shortcut: "Tab"
                    },
                    {
                        actionId: "select",
                        shortcut: "Ctrl+Space"
                    },
                    {
                        actionId: "cut",
                        shortcut: "Ctrl+X"
                    },
                    {
                        actionId: "paste",
                        shortcut: "Ctrl+V"
                    },
                    {
                        actionId: "createFolder",
                        shortcut: "Ctrl+Shift+N"
                    },
                    {
                        actionId: "duplicate",
                        shortcut: "Ctrl+D"
                    },
                    {
                        actionId: "toggleHidden",
                        shortcut: "Ctrl+H"
                    },
                    {
                        actionId: "refresh",
                        shortcut: "Ctrl+R"
                    },
                    {
                        actionId: "stageCopy",
                        shortcut: "Ctrl+Shift+C"
                    },
                    {
                        actionId: "sortFiles",
                        shortcut: "Ctrl+Shift+S"
                    },
                    {
                        actionId: "goHome",
                        shortcut: "Ctrl+Home"
                    },
                    {
                        actionId: "forward",
                        shortcut: "Alt+Right"
                    }
                ]
                    property JsonObject appearance: JsonObject {
                        property bool accentPanels: true
                        property real accentStrength: 0.12
                        property bool showKeyHints: true
                        property bool showKeyHintBar: true
                        property string resultsStyle: "classic"
                        property int panelWidth: 860
                        property int panelBodyHeight: 420
                    }
                    property JsonObject imageSearch: JsonObject {
                        property string imageSearchEngineBaseUrl: ""
                        property bool useCircleSelection: true
                    }
                    property JsonObject clipboard: JsonObject {
                        property int panelWidth: 860
                        property real listColumnRatio: 0.40
                        property bool showMetadata: true
                        property int imageHeight: 200
                        property int previewFontSize: 12
                        property bool enableSloppySearch: false
                        property JsonObject autoDelete: JsonObject {
                            property bool enable: false
                            property int retentionDays: 30
                            property bool wipeOnShutdown: false
                        }
                        property JsonObject detectors: JsonObject {
                            property bool hexColor: true
                            property bool url: true
                            property bool email: true
                            property bool phone: true
                            property bool json: true
                            property bool filePath: true
                            property bool markdown: true
                            property bool number: true
                            property bool multiline: true
                        }
                    }
                    property JsonObject nowPlaying: JsonObject {
                        property bool enable: false
                        property bool showInlineControls: true
                        property bool tintFromArtwork: false
                        property bool showPlayerName: true
                    }
                    property bool showNowPlayingBubble: false
                    property string connectStyle: "connect"
                    property int baseWidth: 580
                    property int baseHeight: 500
                    property string positionStyle: "default"
                    property real centerVerticalRatio: 0.3
                    property JsonObject suggestions: JsonObject {
                        property bool enable: false
                        property int maxSuggestionsPerSection: 5
                        property bool showFrecency: true
                        property bool showCommands: false
                        property bool showApps: true
                        property bool showAliases: true
                        property bool showToggles: true
                        property bool showPanels: true
                        property bool showQuicklinks: true
                    }
                }
                property JsonObject mediaDownloader: JsonObject {
                    property bool enabled: true
                    property string downloadPath: ""
                    property int maxConcurrent: 2
                    property string defaultFormat: "best"
                    property bool embedMetadata: true
                    property bool writeThumbnail: false
                    property bool addChapters: true
                    property string proxy: ""
                    property int rateLimit: 0
                    property bool throttleBypass: false
                    property bool useAria2c: false
                    property string extraArgs: ""
                    property bool keepHistory: false
                    property string lastUsedFormat: "best"
                    property string videoResolution: "best"
                    property string videoCodec: "any"
                    property int audioBitrate: 0
                    property string audioCodec: "any"
                    property string lastUsedResolution: "best"
                    property bool showAdvancedArgs: false
                }
                property JsonObject sidebar: JsonObject {
                    property JsonObject dashboardHeader: JsonObject {
                        property string profileImageType: "user_profile"
                        property string profileImagePath: ""
                        property string avatarShape: "Cookie9Sided"
                        property string textMode: "username"
                        property string customText: ""
                        property string buttonsDesign: "circles"
                    }
                    property string bannerImage: ""
                    property JsonObject dashboardSubHeader: JsonObject {
                        property string greetingSubtextMode: "uptime"
                        property string customText: ""
                    }
                    property string position: "default"
                    property string sidebarStyle: "default"
                    property JsonObject tabletShade: JsonObject {
                        property int edgeDragHeight: 8
                        property bool liveBackdrop: false
                    }
                    property bool keepRightSidebarLoaded: true
                    property bool keepLeftSidebarLoaded: true
                    property bool dashboardEntranceAnimations: false
                    property bool volumeDialogMediaWidget: true
                    property JsonObject bottomGroup: JsonObject {
                        property bool notesTab: true
                    }
                    property JsonObject translator: JsonObject {
                        property bool enable: false
                        property int delay: 300
                    }
                    property JsonObject ai: JsonObject {
                        property bool textFadeIn: false
                        property string density: "comfortable"
                        property bool showTimestamps: false
                        property bool showResponseTime: false
                        property bool showAnswerModel: true
                        property string thinkingDefault: ""
                        property string activityDefault: "auto"
                        property bool autoScroll: true
                        property bool reducedMotion: false
                        property list<string> pinnedModels: []
                        property string sendKey: "enter"
                        property bool renderMarkdown: true
                        property bool renderLatex: true
                        property bool codeWrap: false
                        property bool codeLineNumbers: true
                        property bool collapseLongAnswers: true
                        property list<string> barKeys: ["keys", "advanced", "sessions", "newChat"]
                        property string greeting: ""
                        property bool emptyStateKeys: true
                        property bool soundOnAnswer: false
                    }
                    property JsonObject booru: JsonObject {
                        property bool allowNsfw: false
                        property string defaultProvider: "yandere"
                        property int limit: 20
                        property JsonObject zerochan: JsonObject {
                            property string username: "[unset]"
                        }
                    }
                    property JsonObject cornerOpen: JsonObject {
                        property bool enable: false
                        property bool bottom: false
                        property bool valueScroll: true
                        property bool clickless: false
                        property int cornerRegionWidth: 100
                        property int cornerRegionHeight: 5
                        property bool visualize: false
                        property bool clicklessCornerEnd: true
                        property int clicklessCornerVerticalOffset: 1
                    }
                    property JsonObject quickToggles: JsonObject {
                        property string style: "android"
                        property bool expressive: false
                        property bool useThreeWaySliders: true
                        property JsonObject classic: JsonObject {
                            property list<var> toggles: ["network", "bluetooth", "vpn", "tailscale", "nightLight", "gameMode", "idleInhibitor", "modes", "easyEffects", "cloudflareWarp", "keyboardBacklight"]
                        }
                        property JsonObject androidTablet: JsonObject {
                            property int columns: 4
                            property int layoutVersion: 2
                            property list<var> pages: []
                        }
                        property JsonObject android: JsonObject {
                            property int columns: 4
                            property int layoutVersion: 2
                            property list<var> pages: [[
                                {
                                    "id": "brightnessSlider",
                                    "sizeH": 1,
                                    "sizeW": 4,
                                    "type": "brightnessSlider"
                                },
                                {
                                    "id": "volumeSlider",
                                    "sizeH": 1,
                                    "sizeW": 4,
                                    "type": "volumeSlider"
                                },
                                {
                                    "id": "network",
                                    "sizeH": 1,
                                    "sizeW": 2,
                                    "type": "network"
                                },
                                {
                                    "id": "bluetooth",
                                    "sizeH": 1,
                                    "sizeW": 2,
                                    "type": "bluetooth"
                                },
                                {
                                    "id": "mic",
                                    "sizeH": 1,
                                    "sizeW": 2,
                                    "type": "mic"
                                },
                                {
                                    "id": "audio",
                                    "sizeH": 1,
                                    "sizeW": 2,
                                    "type": "audio"
                                },
                                {
                                    "id": "nightLight",
                                    "sizeH": 1,
                                    "sizeW": 2,
                                    "type": "nightLight"
                                },
                                {
                                    "id": "darkMode",
                                    "sizeH": 1,
                                    "sizeW": 2,
                                    "type": "darkMode"
                                }
                            ]]
                        }
                    }
                    property JsonObject quickSliders: JsonObject {
                        property bool enable: false
                        property bool vertical: false
                        property bool showMic: true
                        property bool showGamma: true
                        property bool showVolume: true
                        property bool showBrightness: false
                    }
                }
                property JsonObject screenRecord: JsonObject {
                    property string savePath: ""
                    property string service: "wf-recorder"
                    property bool useGpu: true
                    property string codec: "auto"
                    property string resolution: "native"
                    property string quality: "balanced"
                    property int framerate: 60
                    property string frameSync: "cfr"
                    property bool recordAudio: false
                    property bool useToolbar: false
                    property string format: "mp4"
                    property string mode: "fullscreen"
                    property bool recordMic: false
                    property string micDevice: ""
                    property int countdown: 0
                    property bool showNotifications: true
                    property bool showEditPrompt: true
                    property bool openInLosslessCut: false
                    property JsonObject keypress: JsonObject {
                        property bool showWhileRecording: false
                        property string position: "bottom"
                        property int marginH: 32
                        property int marginV: 96
                        property int hideDelayMs: 2500
                        property int maxKeys: 5
                        property real scale: 1.0
                        property bool showMouseButtons: false
                        property bool onlyShortcuts: false
                        property bool mergeTyping: true
                    }
                }
                property JsonObject screenSnip: JsonObject {
                    property string savePath: ""
                }
                property JsonObject sounds: JsonObject {
                    property bool enable: true
                    property int volume: 100
                    property string theme: "freedesktop"
                    property bool monoAudio: false
                    property bool notifications: true
                    property bool volumeChange: true
                    property bool battery: false
                    property bool screenshot: true
                    property bool pomodoro: false
                    property bool timer: true
                    property bool alarm: true
                    property bool session: false
                    property bool devices: true
                    property bool lock: false
                    property bool alarmFadeIn: false
                    property int alarmFadeInSeconds: 30
                    property string notificationDefaultPolicy: "play"
                    property list<string> alwaysPlayApps: []
                    property list<string> neverPlayApps: []
                    property JsonObject custom: JsonObject {
                        property string notifications: ""
                        property string volumeChange: ""
                        property string battery: ""
                        property string screenshot: ""
                        property string pomodoro: ""
                        property string timer: ""
                        property string alarm: ""
                        property string session: ""
                        property string devices: ""
                        property string lock: ""
                    }
                }
                property JsonObject soundcore: JsonObject {
                    property string macAddress: ""
                    property string model: "SoundcoreA3028"
                }
                property JsonObject tiling: JsonObject {
                    property bool enable: false
                    property string mode: "quickTile"
                    property bool showOnDragStart: true
                    property bool restoreOnUntile: true
                    property bool keyboardQuickTile: true
                    property bool dragQuickTile: true
                    property JsonObject detection: JsonObject {
                        property bool useKeybinds: true
                        property int idleHz: 5
                        property int activeHz: 90
                        property int trackingTolerancePx: 2
                    }
                    property JsonObject coResize: JsonObject {
                        property bool enable: true
                        property int edgeTolerancePx: 8
                        property bool adoptWorkspace: false
                        property bool releaseWorkspace: false
                    }
                    property JsonObject overlay: JsonObject {
                        property real zoneOpacity: 0.28
                        property real hoveredOpacity: 0.55
                        property int cornerRadius: 12
                        property bool showLabels: true
                        property int fadeDuration: 150
                        property int layoutHintDuration: 1400
                        property int quickTileDuration: 500
                        property bool stackIndicator: true
                    }
                    property JsonObject gaps: JsonObject {
                        property bool followHyprland: true
                        property int outer: 8
                        property int inner: 4
                    }
                    property string defaultPreset: "kde"
                    property list<var> monitors: []
                }
                property JsonObject time: JsonObject {
                    property string format: "hh:mm"
                    property string secondsFormat: "ss"
                    property string shortDateFormat: "dd/MM"
                    property string longDateFormat: "dd/MM/yyyy"
                    property string dateWithYearFormat: "dd/MM/yyyy"
                    property string dateFormat: "MM/dd, ddd"
                    property int firstDayOfWeek: 6
                    property JsonObject pomodoro: JsonObject {
                        property int breakTime: 300
                        property int cyclesBeforeLongBreak: 4
                        property int focus: 1500
                        property int longBreak: 900
                        property bool notify: true
                    }
                    property JsonObject timer: JsonObject {
                        property bool notify: true
                        property list<var> presets: [60, 300, 600, 900, 1800, 3600]
                    }
                    property list<var> worldClocks: []
                    property bool secondPrecision: false
                    property JsonObject alarms: JsonObject {
                        property bool useFullscreenPopup: false
                        property bool showAnalogClock: true
                        property bool showWorldClocks: true
                        property bool showAlarmsSection: true
                        property int snoozeMinutes: 9
                        property int autoSilenceMinutes: 5
                        property int catchUpMinutes: 10
                        property bool wakeFromSuspend: true
                        property int wakeLeadSeconds: 90
                        property int upcomingMinutes: 60
                        property bool showUpcoming: true
                    }
                }
                property JsonObject updates: JsonObject {
                    property bool enableCheck: true
                    property int checkInterval: 120
                    property int adviseUpdateThreshold: 75
                    property int stronglyAdviseUpdateThreshold: 200
                }
                property JsonObject wallpaperSelector: JsonObject {
                    property bool useSystemFileDialog: false
                    property list<var> directories: []
                    property bool useCustomDefaultPath: false
                    property string customDefaultPath: ""
                    property string sortField: "modified"
                    property bool sortReversed: false
                }
                property JsonObject windows: JsonObject {
                    property bool showTitlebar: true
                    property bool centerTitle: true
                }
                property JsonObject hacks: JsonObject {
                    property int arbitraryRaceConditionDelay: 20
                }
                property JsonObject workSafety: JsonObject {
                    property JsonObject enable: JsonObject {
                        property bool wallpaper: false
                        property bool clipboard: false
                    }
                    property JsonObject triggerCondition: JsonObject {
                        property list<string> networkNameKeywords: ["airport", "cafe", "college", "company", "eduroam", "free", "guest", "public", "school", "university"]
                        property list<string> fileKeywords: ["anime", "booru", "ecchi", "hentai", "yande.re", "konachan", "breast", "nipples", "pussy", "nsfw", "spoiler", "girl"]
                        property list<string> linkKeywords: ["hentai", "porn", "sukebei", "hitomi.la", "rule34", "gelbooru", "fanbox", "dlsite"]
                    }
                }
                property JsonObject wallpapers: JsonObject {
                    property string service: "wallhaven"
                    property string sort: "favourites"
                    property bool showAnimeResults: false
                    property JsonObject paths: JsonObject {
                        property string download: ""
                        property string nsfw: ""
                    }
                }
                property JsonObject waffles: JsonObject {
                    property JsonObject tweaks: JsonObject {
                        property bool switchHandlePositionFix: true
                        property bool smootherMenuAnimations: true
                        property bool smootherSearchBar: true
                    }
                    property JsonObject bar: JsonObject {
                        property bool bottom: true
                        property bool leftAlignApps: false
                    }
                    property JsonObject actionCenter: JsonObject {
                        property list<string> toggles: ["network", "bluetooth", "easyEffects", "powerProfile", "idleInhibitor", "nightLight", "darkMode", "antiFlashbang", "cloudflareWarp", "mic", "musicRecognition", "notifications", "onScreenKeyboard", "gameMode", "screenSnip", "colorPicker", "videoEditor"]
                    }
                    property JsonObject calendar: JsonObject {
                        property bool force2CharDayOfWeek: true
                    }
                }
            }
    }
}
