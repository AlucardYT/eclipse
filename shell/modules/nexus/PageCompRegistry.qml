pragma Singleton

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components.rows
import qs.components
import qs.services
import qs.modules.nexus.common
import qs.modules.nexus.pages
import qs.modules.nexus.pages.apps
import qs.modules.nexus.pages.audio
import qs.modules.nexus.pages.bluetooth
import qs.modules.nexus.pages.network
import qs.modules.nexus.pages.panels
import qs.modules.nexus.pages.services
import qs.modules.nexus.pages.wallandstyle
import qs.modules.nexus.pages.panels.taskbar
import qs.modules.nexus.pages.background
import qs.modules.nexus.pages.tokens
import qs.modules.nexus.pages.hyprland
import qs.modules.nexus.pages.displays
import qs.i18n

QtObject {
    id: root

    readonly property list<Component> pageComps: [
        Component {
            StackPage {
                Component {
                    WallpaperAndStyle {}
                }
                Component {
                    WallpaperSelect {}
                }
                Component {
                    WallpaperCategory {}
                }
                Component {
                    ColourSelect {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    BackgroundPage {}
                }
                Component {
                    DesktopClockPage {}
                }
                Component {
                    DesktopLyricsPage {}
                }
                Component {
                    VisualiserPage {}
                }
                Component {
                    End4ClockPage {}
                }
                Component {
                    WallpaperBeatPage {}
                }
                Component {
                    ParallaxPage {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    TokensPage {}
                }
                Component {
                    RoundingSpacingPage {}
                }
                Component {
                    FontSizesPage {}
                }
                Component {
                    BarDashboardPage {}
                }
                Component {
                    WindowLockPage {}
                }
                Component {
                    ShellElementsPage {}
                }
            }
        },

        Component {
            StackPage {
                Component {
                    NetworkPage {}
                }
                Component {
                    EthernetDetailPage {}
                }
                Component {
                    AddNetworkPage {}
                }
                Component {
                    NetworkDetailPage {}
                }
                Component {
                    AddVpnPage {}
                }
                Component {
                    AllNetworksPage {}
                }
                Component {
                    SavedNetworksPage {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    BluetoothPage {}
                }
                Component {
                    BtDeviceInfo {}
                }
                Component {
                    BluetoothPairing {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    AudioPage {}
                }
                Component {
                    AppVolumes {}
                }
                Component {
                    SoundThemePage {}
                }
            }
        },

        Component {
            StackPage {
                Component {
                    PanelsPage {}
                }
                Component {
                    DashboardPanel {}
                }
                Component {
                    TaskbarPanel {}
                }
                Component {
                    LauncherPanel {}
                }
                Component {
                    SidebarPanel {}
                }
                Component {
                    UtilitiesPanel {}
                }

                Component {
                    BarComponents {}
                }
                Component {
                    BarWorkspaces {}
                }
                Component {
                    BarActiveWindow {}
                }
                Component {
                    BarTray {}
                }
                Component {
                    BarStatusIcons {}
                }
                Component {
                    BarClock {}
                }
                Component {
                    BarDock {}
                }
                Component {
                    BarGithub {}
                }
                Component {
                    BarSpotify {}
                }

                Component {
                    DockPanel {}
                }

                Component {
                    CheatsheetPanel {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    AppsPage {}
                }
                Component {
                    AllApps {}
                }
                Component {
                    AppInfo {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    StartupPage {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    HyprlandPage {}
                }
                Component {
                    HyprVariablesPage {}
                }
                Component {
                    HyprKeybindsPage {}
                }
                Component {
                    UserConfigPage {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    ServicesPage {}
                }
                Component {
                    NotificationsPage {}
                }
                Component {
                    GameModePage {}
                }
                Component {
                    GameModeTargetsPage {}
                }
                Component {
                    ArpcPage {}
                }
                Component {
                    PipPage {}
                }
                Component {
                    QuickSharePage {}
                }
            }
        },

        Component {
            StackPage {
                Component {
                    DisplaysPage {}
                }
                Component {
                    WorkspacesPage {}
                }
                Component {
                    WorkspaceRulePage {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    PluginsPage {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    GamePanelPage {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    LanguageAndRegion {}
                }
            }
        },

        Component {
            StackPage {
                Component {
                    AboutPage {}
                }
            }
        },
        Component {
            StackPage {
                Component {
                    HomePage {}
                }
            }
        }
    ]

    readonly property Component placeholderComp: Component {
        PlaceholderComp {}
    }

    component PlaceholderComp: Item {
        property NexusState nState

        ColumnLayout {
            anchors.centerIn: parent
            spacing: Tokens.padding.extraSmall

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                text: "handyman"
                color: Colours.palette.m3outlineVariant
                fontStyle: Tokens.font.icon.extraLarge
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: Tr.tr("Page under construction")
                color: Colours.palette.m3outlineVariant
                font: Tokens.font.title.large
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: Tr.tr("Coming soon")
                color: Colours.palette.m3outlineVariant
                font: Tokens.font.body.large
            }
        }
    }
}
