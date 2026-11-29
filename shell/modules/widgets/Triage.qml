pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Eclipse.Config
import qs.components
import qs.components.controls
import qs.services
import qs.utils
import qs.i18n

Singleton {
    id: root

    property var dialog: null

    function abrir(): void {
        if (dialog) {
            Hypr.dispatch(Hypr.usingLua ? `hl.dsp.focus({ window = "title:^${Tr.tr("Widgets: yes or no")}$" })` : `focuswindow title:^${Tr.tr("Widgets: yes or no")}$`);
            return;
        }
        dialog = comp.createObject(dummy);
    }

    function close(): void {
        dialog?.destroy();
        dialog = null;
    }

    QtObject {
        id: dummy
    }

    FileView {
        id: file

        path: `${Paths.config}/widgets-triagem.json`
        watchChanges: false
        printErrors: false
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: store

            property var votos: ({})
        }
    }

    readonly property var votes: store.votos
    readonly property int yesCount: Object.values(store.votos).filter(v => v === "sim").length
    readonly property int noCount: Object.values(store.votos).filter(v => v === "nao").length

    function vote(id: string, ballot: string): void {
        const v = Object.assign({}, store.votos);
        if (ballot)
            v[id] = ballot;
        else
            delete v[id];
        store.votos = v;
    }

    Component {
        id: comp

        FloatingWindow {
            id: win

            readonly property var queue: Widgets.catalog
            property int position: 0
            Component.onCompleted: position = next(0)
            readonly property var current: position < queue.length ? queue[position] : null
            property var history: []

            function decide(ballot: string): void {
                if (!current)
                    return;
                history = [...history, position];
                root.vote(current.id, ballot);
                position = next(position + 1);
            }

            function next(from: int): int {
                for (let i = from; i < queue.length; i++)
                    if (!root.votes[queue[i].id])
                        return i;
                return queue.length;
            }

            function goBack(): void {
                if (!history.length)
                    return;
                const i = history[history.length - 1];
                history = history.slice(0, -1);
                root.vote(queue[i].id, "");
                position = i;
            }

            title: Tr.tr("Widgets: yes or no")
            color: Colours.tPalette.m3surface
            surfaceFormat.opaque: false
            implicitWidth: 760
            implicitHeight: 760
            minimumSize.width: 600
            minimumSize.height: 640

            onVisibleChanged: if (!visible)
                root.close()
            onCurrentChanged: card.loadPreview()

            Item {
                anchors.fill: parent
                focus: true
                Keys.onLeftPressed: card.fling(-1)
                Keys.onRightPressed: card.fling(1)
                Keys.onPressed: ev => {
                    if (ev.key === Qt.Key_Backspace || ev.key === Qt.Key_Z)
                        win.goBack();
                    else if (ev.key === Qt.Key_Escape)
                        root.close();
                }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Tokens.padding.extraLarge
                spacing: Tokens.spacing.large

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        text: "widgets"
                        color: Colours.palette.m3primary
                        fontStyle: Tokens.font.icon.large
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Widgets: yes or no")
                        font: Tokens.font.title.large
                    }

                    Chip {
                        icon: "favorite"
                        label: root.yesCount
                        tint: Colours.palette.m3primary
                    }

                    Chip {
                        icon: "close"
                        label: root.noCount
                        tint: Colours.palette.m3error
                    }
                }

                StyledRect {
                    Layout.fillWidth: true
                    implicitHeight: 6
                    radius: 3
                    color: Colours.tPalette.m3surfaceContainerHigh

                    StyledRect {
                        width: parent.width * Math.min(1, (root.yesCount + root.noCount) / Math.max(1, win.queue.length))
                        height: parent.height
                        radius: 3
                        color: Colours.palette.m3primary

                        Behavior on width {
                            Anim {}
                        }
                    }
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Tr.tr("%1 of %2 · ← no · → yes · Backspace undo").arg(Math.min(root.yesCount + root.noCount + 1, win.queue.length)).arg(win.queue.length)
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Surface {
                        id: card

                        readonly property real dragOffset: x - baseX
                        readonly property real baseX: (parent.width - width) / 2

                        function loadPreview(): void {
                            x = baseX;
                            opacity = 1;
                            rotation = 0;
                            if (win.current)
                                preview.setSource(Qt.resolvedUrl(`types/${win.current.arquivo}`), {
                                    isPreview: true
                                });
                            else
                                preview.source = "";
                        }

                        function fling(direction: int): void {
                            if (!win.current || flight.running)
                                return;
                            flight.direction = direction;
                            flight.start();
                        }

                        visible: !!win.current
                        width: Math.min(parent.width, 560)
                        height: parent.height
                        x: baseX
                        radius: Tokens.rounding.extraLarge
                        level: Surface.High
                        rotation: dragOffset / 30
                        Component.onCompleted: loadPreview()

                        StyledRect {
                            anchors.fill: parent
                            radius: parent.radius
                            color: card.dragOffset > 0 ? Colours.palette.m3primary : Colours.palette.m3error
                            opacity: Math.min(0.35, Math.abs(card.dragOffset) / 400)
                            z: 2
                        }

                        MaterialIcon {
                            anchors.top: parent.top
                            anchors.margins: Tokens.padding.extraLarge
                            anchors.left: card.dragOffset > 0 ? parent.left : undefined
                            anchors.right: card.dragOffset < 0 ? parent.right : undefined
                            z: 3
                            text: card.dragOffset > 0 ? "favorite" : "close"
                            fill: 1
                            color: card.dragOffset > 0 ? Colours.palette.m3primary : Colours.palette.m3error
                            fontStyle: Tokens.font.icon.size(64).build()
                            opacity: Math.min(1, Math.abs(card.dragOffset) / 120)
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Tokens.padding.large
                            spacing: Tokens.spacing.medium

                            StyledClippingRect {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: Tokens.rounding.large
                                color: Colours.palette.m3surfaceContainerLowest

                                Image {
                                    anchors.fill: parent
                                    source: Wallpapers.getThumbnailPath(Wallpapers.actualCurrent) ? Qt.resolvedUrl(Wallpapers.getThumbnailPath(Wallpapers.actualCurrent)) : ""
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    opacity: 0.8
                                }

                                Item {
                                    id: stage

                                    anchors.fill: parent
                                    anchors.margins: Tokens.padding.extraLarge

                                    Loader {
                                        id: preview

                                        readonly property real fit: item ? Math.min(1.4, stage.width / Math.max(1, item.implicitWidth), stage.height / Math.max(1, item.implicitHeight)) : 1

                                        anchors.centerIn: parent
                                        width: item?.implicitWidth ?? 0
                                        height: item?.implicitHeight ?? 0
                                        scale: fit
                                        enabled: false
                                    }

                                    StyledText {
                                        anchors.centerIn: parent
                                        visible: preview.status === Loader.Error
                                        text: Tr.tr("Failed to load")
                                        color: Colours.palette.m3error
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Tokens.spacing.small

                                StyledText {
                                    Layout.fillWidth: true
                                    text: win.current?.nome ?? ""
                                    font: Tokens.font.title.medium
                                    elide: Text.ElideRight
                                }

                                Chip {
                                    label: win.current?.categoria ?? ""
                                    tint: Colours.palette.m3secondary
                                }

                                Chip {
                                    visible: (win.current?.id ?? "").startsWith("cael_") || (win.current?.id ?? "").startsWith("eclipse_")
                                    label: "Caelestia"
                                    tint: Colours.palette.m3tertiary
                                }
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: win.current?.descricao ?? ""
                                color: Colours.palette.m3onSurfaceVariant
                                font: Tokens.font.body.medium
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                        }

                        DragHandler {
                            id: pull

                            yAxis.enabled: false
                            onActiveChanged: {
                                if (active)
                                    return;
                                if (card.dragOffset > 140)
                                    card.fling(1);
                                else if (card.dragOffset < -140)
                                    card.fling(-1);
                                else
                                    snapBack.start();
                            }
                        }

                        NumberAnimation {
                            id: snapBack

                            target: card
                            property: "x"
                            to: card.baseX
                            duration: 250
                            easing.type: Easing.OutBack
                        }

                        ParallelAnimation {
                            id: flight

                            property int direction: 1

                            onFinished: win.decide(direction > 0 ? "sim" : "nao")

                            NumberAnimation {
                                target: card
                                property: "x"
                                to: card.baseX + flight.direction * 700
                                duration: 260
                                easing.type: Easing.InCubic
                            }

                            NumberAnimation {
                                target: card
                                property: "opacity"
                                to: 0
                                duration: 260
                            }
                        }
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        visible: !win.current
                        spacing: Tokens.spacing.medium

                        MaterialIcon {
                            Layout.alignment: Qt.AlignHCenter
                            text: "task_alt"
                            color: Colours.palette.m3primary
                            fontStyle: Tokens.font.icon.size(72).build()
                        }

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Tr.tr("Done! %1 yes · %2 no").arg(root.yesCount).arg(root.noCount)
                            font: Tokens.font.title.large
                        }

                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: Tr.tr("Votes saved. You can close this.")
                            color: Colours.palette.m3onSurfaceVariant
                        }
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: Tokens.spacing.large

                    IconButton {
                        icon: "close"
                        isRound: true
                        shapeMorph: true
                        font: Tokens.font.icon.large
                        padding: Tokens.padding.large
                        inactiveColour: Colours.palette.m3errorContainer
                        inactiveOnColour: Colours.palette.m3onErrorContainer
                        disabled: !win.current
                        onClicked: card.fling(-1)
                    }

                    IconButton {
                        type: IconButton.Tonal
                        icon: "undo"
                        isRound: true
                        shapeMorph: true
                        disabled: win.history.length === 0
                        onClicked: win.goBack()
                    }

                    IconButton {
                        icon: "favorite"
                        isRound: true
                        shapeMorph: true
                        font: Tokens.font.icon.large
                        padding: Tokens.padding.large
                        disabled: !win.current
                        onClicked: card.fling(1)
                    }
                }
            }
        }
    }

    component Chip: StyledRect {
        id: chip

        property string icon: ""
        property var label: ""
        property color tint

        implicitWidth: chipRow.implicitWidth + Tokens.padding.medium * 2
        implicitHeight: chipRow.implicitHeight + Tokens.padding.small
        radius: Tokens.rounding.full
        color: Qt.alpha(tint, 0.18)

        Row {
            id: chipRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                visible: chip.icon !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: chip.icon
                fill: 1
                color: chip.tint
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: chip.label
                color: chip.tint
                font: Tokens.font.label.large
            }
        }
    }
}
