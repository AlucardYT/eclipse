pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.components.containers
import qs.services
import qs.i18n
import qs.modules.dashboard as Dashboard

Item {
    id: root

    required property ScreenState screenState

    property bool aiStreaming: false

    readonly property bool aiAvailable: ClaudeConfig.enabled || GlobalConfig.ai.enableOllama || GlobalConfig.ai.enableOpenRouter === true || GlobalConfig.ai.enableOpenClaw === true

    readonly property var tabs: {
        const t = [];
        if (aiAvailable)
            t.push({ id: "ai", label: Tr.tr("Inteligência"), icon: "neurology" });
        t.push({ id: "tradutor", label: Tr.tr("Tradutor"), icon: "translate" });
        t.push({ id: "midia", label: Tr.tr("Mídia"), icon: "music_note" });
        t.push({ id: "telefone", label: Tr.tr("Telefone"), icon: "smartphone" });
        return t;
    }

    readonly property string activeTab: tabs.some(t => t.id === screenState.assistantTab) ? screenState.assistantTab : tabs[0].id
    readonly property int activeIndex: Math.max(0, tabs.findIndex(t => t.id === activeTab))

    function select(id: string): void {
        screenState.assistantTab = id;
    }

    focus: true
    Keys.onEscapePressed: screenState.assistant = false
    // Ctrl+PageUp/PageDown troca de aba, como no ii
    Keys.onPressed: event => {
        if (!(event.modifiers & Qt.ControlModifier))
            return;
        if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) {
            const n = tabs.length;
            const i = (activeIndex + (event.key === Qt.Key_PageDown ? 1 : n - 1)) % n;
            select(tabs[i].id);
            event.accepted = true;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Tokens.spacing.medium

        // ---------- abas em pílula ----------
        StyledRect {
            id: tabBar

            Layout.fillWidth: true
            implicitHeight: tabRow.implicitHeight + Tokens.padding.small * 2
            radius: Tokens.rounding.full
            color: Colours.tPalette.m3surfaceContainer

            RowLayout {
                id: tabRow

                anchors.fill: parent
                anchors.margins: Tokens.padding.small
                spacing: 0

                Repeater {
                    id: tabRepeater

                    model: root.tabs

                    delegate: Item {
                        id: tab

                        required property var modelData
                        required property int index
                        readonly property bool active: root.activeTab === modelData.id

                        // aba ativa mostra ícone + nome; as outras só o ícone
                        Layout.fillWidth: active
                        Layout.preferredWidth: active ? -1 : tabIcon.implicitWidth + Tokens.padding.large * 2
                        implicitWidth: tabContent.implicitWidth + Tokens.padding.large * 2
                        implicitHeight: tabContent.implicitHeight + Tokens.padding.small * 2

                        StyledRect {
                            anchors.fill: parent
                            radius: Tokens.rounding.full
                            color: Colours.palette.m3secondaryContainer
                            opacity: tab.active ? 1 : 0

                            Behavior on opacity {
                                Anim {
                                    type: Anim.DefaultEffects
                                }
                            }
                        }

                        StateLayer {
                            radius: Tokens.rounding.full
                            color: Colours.palette.m3onSurface
                            onClicked: root.select(tab.modelData.id)
                        }

                        RowLayout {
                            id: tabContent

                            anchors.centerIn: parent
                            spacing: Tokens.spacing.small

                            MaterialIcon {
                                id: tabIcon

                                text: tab.modelData.icon
                                color: tab.active ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                fontStyle: Tokens.font.icon.small
                                fill: tab.active ? 1 : 0

                                Behavior on fill {
                                    Anim {
                                        type: Anim.DefaultEffects
                                    }
                                }
                            }

                            StyledText {
                                text: tab.modelData.label
                                color: tab.active ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.label.medium
                                visible: tab.active
                            }
                        }
                    }
                }
            }
        }

        // ---------- conteúdo ----------
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Page {
                tabId: "ai"

                AiAssistant {
                    id: ai

                    anchors.fill: parent
                    onIsStreamingChanged: root.aiStreaming = isStreaming
                }
            }

            Page {
                tabId: "tradutor"

                Tradutor {
                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                }
            }

            Page {
                tabId: "midia"

                Midia {
                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                }
            }

            Page {
                tabId: "telefone"

                StyledFlickable {
                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                    contentHeight: elo.implicitHeight
                    clip: true

                    Dashboard.EloTab {
                        id: elo

                        width: parent.width
                    }
                }
            }
        }
    }

    // Cada aba: entra deslizando do lado certo, como na sidebar
    component Page: StyledRect {
        id: page

        required property string tabId
        readonly property int myIndex: root.tabs.findIndex(t => t.id === tabId)
        readonly property bool current: root.activeTab === tabId

        width: parent.width
        height: parent.height
        radius: Tokens.rounding.large
        color: Colours.tPalette.m3surfaceContainerLow
        x: current ? 0 : (myIndex < root.activeIndex ? -width : width)
        opacity: current ? 1 : 0
        visible: myIndex >= 0 && opacity > 0

        Behavior on x {
            Anim {
                type: Anim.DefaultSpatial
            }
        }
        Behavior on opacity {
            Anim {
                type: Anim.DefaultSpatial
            }
        }
    }
}
