import QtQuick
import QtQuick.Layouts
import Quickshell

import qs.services

import Qt5Compat.GraphicalEffects
import qs.modules.widgets.ii

AbstractBackgroundWidget {
    id: root

    configEntryName: "photo"

    implicitWidth: 260
    implicitHeight: 260

    readonly property color expressiveInnerShape: WidgetColorScheme.innerShapeColor

    StyledDropShadow {
        target: outerCircle
        visible: Config.options.background.widgets.enableShadows ?? true
    }

    Rectangle {
        id: outerCircle
        anchors.fill: parent
        color: WidgetColorScheme.tintBackground(WidgetColorScheme.cardBgColor)
        radius: width / 2
    }

    readonly property string cleanSource: {
        let path = (root.instanceImagePath !== undefined ? root.instanceImagePath : Config.options.background.widgets.photo.imagePath) || Wallpapers.actualCurrent;
        if (!path || path === "") return "";
        const qIdx = path.indexOf("?");
        if (qIdx !== -1) path = path.substring(0, qIdx);
        return path.startsWith("file://") ? path : ("file://" + path);
    }

    readonly property bool isAnimated: {
        const lower = root.cleanSource.toLowerCase();
        return lower.includes(".gif") || lower.includes(".webp");
    }

    readonly property bool shouldPlay: {
        return root.visible && root.opacity > 0 && root.isAnimated
            && !GlobalStates.screenLocked
            && !GlobalStates.activeWorkspaceHasWindows;
    }

    readonly property real windowDpr: Math.max(1, (QsWindow.window as QsWindow)?.devicePixelRatio ?? 1)
    property real dprLatched: 1
    function updateDpr() {
        if (root.windowDpr > root.dprLatched) root.dprLatched = root.windowDpr;
    }

    readonly property real decodeScale: root.dprLatched * root.renderScale
    property int decodeWidth: 0
    property int decodeHeight: 0
    function updateDecodeBox() {
        if (root._resizeActive || root.width <= 0 || root.height <= 0) return;
        root.decodeWidth = Math.ceil(root.width * root.decodeScale / 64) * 64;
        root.decodeHeight = Math.ceil(root.height * root.decodeScale / 64) * 64;
    }

    onWindowDprChanged: root.updateDpr()
    onDecodeScaleChanged: root.updateDecodeBox()
    onWidthChanged: root.updateDecodeBox()
    onHeightChanged: root.updateDecodeBox()
    on_ResizeActiveChanged: root.updateDecodeBox()
    Component.onCompleted: {
        root.updateDpr();
        root.updateDecodeBox();
    }

    Item {
        anchors.fill: outerCircle
        anchors.margins: 8

        MaterialShape {
            id: photoShape
            anchors.fill: parent
            shape: MaterialShape.Shape.Cookie12Sided
            color: WidgetColorScheme.tintBackground(WidgetColorScheme.innerShapeColor)
        }

        Image {
            id: staticImg
            anchors.fill: parent
            source: (root.decodeWidth <= 0 || root.isAnimated) ? "" : root.cleanSource
            sourceSize: Qt.size(root.decodeWidth, root.decodeHeight)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true
            property bool everLoaded: false
            onStatusChanged: if (status === Image.Ready) staticImg.everLoaded = true
            visible: !root.isAnimated && (status === Image.Ready || staticImg.everLoaded)

            layer.enabled: true
            layer.smooth: true
            layer.effect: OpacityMask {
                maskSource: MaterialShape {
                    width: staticImg.width
                    height: staticImg.height
                    shape: MaterialShape.Shape.Cookie12Sided
                }
            }
        }

        AnimatedImage {
            id: photoImage
            anchors.fill: parent
            source: root.isAnimated ? root.cleanSource : ""
            fillMode: Image.PreserveAspectCrop
            playing: root.shouldPlay
            paused: !root.shouldPlay
            asynchronous: true
            cache: false
            visible: root.isAnimated && status === Image.Ready

            layer.enabled: true
            layer.smooth: true
            layer.effect: OpacityMask {
                maskSource: MaterialShape {
                    width: photoImage.width
                    height: photoImage.height
                    shape: MaterialShape.Shape.Cookie12Sided
                }
            }
        }
    }

    PhotoDropArea {
        anchors.fill: outerCircle
        entryName: root.configEntryName
        instanceId: root.widgetInstance?.id ?? ""
        shapeMode: "circle"
    }
}
