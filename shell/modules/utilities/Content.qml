pragma ComponentBehavior: Bound

import "cards"
import QtQuick
import QtQuick.Layouts
import Eclipse
import Eclipse.Config
import qs.components
import qs.services
import qs.modules.bar.popouts as BarPopouts
import qs.modules.sidebar as SB
import qs.i18n

Item {
    id: root

    required property var props
    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts

    readonly property bool recordVisible: Recorder.running || Recorder.finishedPath !== ""
    readonly property bool mediaActive: recordVisible || QuickShare.isEnabled
    readonly property int enabledCards: (calendar.active ? 1 : 0) + (idleInhibit.active ? 1 : 0) + (mediaActive ? 1 : 0) + (toggles.active ? 1 : 0)

    readonly property real nonAnimHeight: {
        let h = 0;
        if (calendar.active)
            h += calendar.item?.implicitHeight ?? 0;
        if (idleInhibit.active) h += (idleInhibit.item as Tiles)?.nonAnimHeight ?? 0;
        if (toggles.active) h += (toggles.item as Toggles)?.implicitHeight ?? 0;
        if (mediaActive && mediaLoader.item) {
            h += mediaLoader.item.nonAnimHeight;
        }
        h += layout.spacing * Math.max(0, enabledCards - 1);
        return h;
    }

    implicitHeight: layout.implicitHeight

    ColumnLayout {
        id: layout

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Tokens.spacing.medium

        Loader {
            id: calendar

            Layout.fillWidth: true
            active: true
            visible: active

            sourceComponent: SB.Header {
                screenState: root.screenState
                active: root.screenState.utilities
            }
        }

        Loader {
            id: idleInhibit

            Layout.fillWidth: true
            active: Config.utilities.cards.keepAwake
            visible: active

            sourceComponent: Tiles {
                objectName: "utilitiesKeepAwake"
                screenState: root.screenState
            }
        }

        Loader {
            id: mediaLoader

            Layout.fillWidth: true
            active: root.mediaActive
            visible: active
            z: 1

            sourceComponent: ColumnLayout {
                id: mediaLayout

                property int currentIndex: 0
                property bool animEnabled: false

                property real lastValidItemHeight: 0
                property real nonAnimHeight: {
                    const swipeItem = mediaFlickable.currentItem ? mediaFlickable.currentItem.item : null;
                    const itemHeight = swipeItem ? (swipeItem.nonAnimHeight ?? swipeItem.implicitHeight) : lastValidItemHeight;
                    return itemHeight + (mediaRepeater.count > 1 ? bgRow.implicitHeight + spacing : 0);
                }

                spacing: Tokens.spacing.small

                onCurrentIndexChanged: {
                    animEnabled = true;
                    animDisableTimer.restart();
                }

                onNonAnimHeightChanged: {
                    const swipeItem = mediaFlickable.currentItem ? mediaFlickable.currentItem.item : null;
                    if (swipeItem) {
                        lastValidItemHeight = (swipeItem.nonAnimHeight ?? swipeItem.implicitHeight);
                    }
                }

                Timer {
                    id: animDisableTimer
                    interval: 400
                    onTriggered: mediaLayout.animEnabled = false
                }

                Behavior on nonAnimHeight {
                    enabled: mediaLayout.animEnabled
                    Anim {}
                }

                Flickable {
                    id: mediaFlickable

                    readonly property Item currentItem: {
                        mediaRepeater.count;
                        mediaRepeater.dummy;
                        return mediaRepeater.itemAt(mediaLayout.currentIndex);
                    }

                    property real lastValidImplicitHeight: 0
                    property real lastValidContentX: 0

                    Layout.fillWidth: true
                    clip: true
                    interactive: mediaRepeater.count > 1

                    flickableDirection: Flickable.HorizontalFlick
                    implicitHeight: currentItem ? currentItem.implicitHeight : lastValidImplicitHeight
                    contentX: currentItem ? currentItem.x : lastValidContentX
                    contentWidth: mediaRow.implicitWidth
                    contentHeight: mediaRow.implicitHeight

                    onImplicitHeightChanged: {
                        if (currentItem) lastValidImplicitHeight = currentItem.implicitHeight;
                    }

                    onContentXChanged: {
                        if (currentItem && !moving) lastValidContentX = contentX;

                        if (!moving || !currentItem)
                            return;

                        const x = contentX - currentItem.x;
                        if (x > currentItem.width / 2)
                            mediaLayout.currentIndex = Math.min(mediaLayout.currentIndex + 1, mediaRepeater.count - 1);
                        else if (x < -currentItem.width / 2)
                            mediaLayout.currentIndex = Math.max(mediaLayout.currentIndex - 1, 0);
                    }

                    onDragEnded: {
                        if (!currentItem)
                            return;

                        const x = contentX - currentItem.x;
                        if (x > currentItem.width / 10)
                            mediaLayout.currentIndex = Math.min(mediaLayout.currentIndex + 1, mediaRepeater.count - 1);
                        else if (x < -currentItem.width / 10)
                            mediaLayout.currentIndex = Math.max(mediaLayout.currentIndex - 1, 0);
                        else
                            contentX = Qt.binding(() => currentItem ? currentItem.x : lastValidContentX);
                    }

                    Row {
                        id: mediaRow
                        spacing: Tokens.spacing.medium

                        Repeater {
                            id: mediaRepeater

                            property int dummy: 0

                            model: {
                                const pages = [];
                                if (root.recordVisible) pages.push("record");
                                if (QuickShare.isEnabled) pages.push("quickShare");
                                return pages;
                            }

                            onCountChanged: {
                                mediaLayout.animEnabled = true;
                                animDisableTimer.restart();
                            }
                            onItemAdded: dummy++

                            Loader {
                                required property int index
                                required property string modelData
                                active: true
                                sourceComponent: modelData === "record" ? recordComp : quickShareComp

                                width: mediaFlickable.width
                            }
                        }
                    }

                    Behavior on contentX {
                        Anim {}
                    }

                    Behavior on implicitHeight {
                        enabled: mediaLayout.animEnabled
                        Anim {}
                    }
                }

                Item {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: bgRow.implicitWidth
                    implicitHeight: mediaRepeater.count > 1 ? bgRow.implicitHeight : 0
                    opacity: mediaRepeater.count > 1 ? 1 : 0
                    visible: implicitHeight > 0

                    Behavior on implicitHeight {
                        enabled: mediaLayout.animEnabled
                        Anim {}
                    }
                    Behavior on opacity {
                        enabled: mediaLayout.animEnabled
                        Anim {}
                    }

                    Row {
                        id: bgRow
                        spacing: Tokens.spacing.small

                        Repeater {
                            model: mediaRepeater.count

                            StyledRect {
                                required property int index
                                width: Tokens.spacing.medium
                                height: Tokens.spacing.small
                                radius: Tokens.rounding.full
                                color: Colours.palette.m3surfaceVariant
                            }
                        }
                    }

                    StyledRect {
                        width: Tokens.spacing.medium
                        height: Tokens.spacing.small
                        radius: Tokens.rounding.full
                        color: Colours.palette.m3primary
                        x: mediaLayout.currentIndex * (Tokens.spacing.medium + Tokens.spacing.small)

                        Behavior on x { Anim { type: Anim.DefaultEffects } }
                    }
                }
            }
        }

        Loader {
            id: toggles

            Layout.fillWidth: true
            active: Config.utilities.cards.quickToggles
            visible: active

            sourceComponent: Toggles {
                objectName: "utilitiesQuickToggles"

                screenState: root.screenState
                popouts: root.popouts
            }
        }
    }

    Component {
        id: recordComp
        Record {
            objectName: "utilitiesScreenRecorder"
            props: root.props
            screenState: root.screenState
        }
    }

    Component {
        id: quickShareComp
        QuickShareList {
            objectName: "utilitiesQuickShare"
            props: root.props
            screenState: root.screenState
        }
    }

    DeleteModal {
        path: root.props.recordingConfirmDelete
        title: Tr.tr("Delete recording?")
        message: Tr.tr("Recording '%1' will be permanently deleted.")
        onDismissed: root.props.recordingConfirmDelete = ""
        onConfirmed: path => {
            CUtils.deleteFile(Qt.resolvedUrl(path));
            if (path === Recorder.finishedPath)
                Recorder.dismissFinished();
            root.props.recordingConfirmDelete = "";
        }
    }

    DeleteModal {
        path: root.props.quickShareConfirmDeletePath
        title: Tr.tr("Delete file?")
        message: Tr.tr("File '%1' will be permanently deleted.")
        onDismissed: {
            root.props.quickShareConfirmDeletePath = "";
            root.props.quickShareConfirmDeleteIndex = -1;
        }
        onConfirmed: path => {
            CUtils.deleteFile(Qt.resolvedUrl("file://" + path));
            if (root.props.quickShareConfirmDeleteIndex >= 0)
                QuickShare.removeHistoryEntry(root.props.quickShareConfirmDeleteIndex);
            root.props.quickShareConfirmDeletePath = "";
            root.props.quickShareConfirmDeleteIndex = -1;
        }
    }

    QuickShareDeviceSelector {
        props: root.props
    }
}
