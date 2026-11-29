import QtQuick
import QtQuick.Layouts
import Quickshell
import QtQuick.Effects
import Qt5Compat.GraphicalEffects

import qs.services
import qs.modules.widgets.ii

AbstractBackgroundWidget {
    id: root

    configEntryName: "photo_weather_2x1"

    implicitWidth: 492
    implicitHeight: 240

    readonly property var currentData: Weather.data

    readonly property color cardBgColor: WidgetColorScheme.cardBgColor
    readonly property color textColorOnBg: WidgetColorScheme.textColorOnBg
    readonly property color subtextColorOnBg: WidgetColorScheme.subtextColorOnBg

    StyledDropShadow {
        id: shadowEffect
        target: outerBorder
        visible: Config.options.background.widgets.enableShadows ?? true
    }

    readonly property string cleanSource: {
        let entry = Config.options.background.widgets[root.configEntryName];
        let path = root.instanceImagePath !== undefined ? root.instanceImagePath
            : ((entry && entry.imagePath && entry.imagePath !== "") ? entry.imagePath : (Config.options.background.widgets.photo.imagePath || Wallpapers.actualCurrent));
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

    Rectangle {
        id: outerBorder
        anchors.fill: parent
        radius: Appearance.rounding.windowRounding
        color: "transparent"
        border.color: WidgetColorScheme.cardBgColor
        border.width: 4

        Item {
            id: innerContent
            anchors.fill: parent
            anchors.margins: outerBorder.border.width / 2

            Rectangle {
                id: fallbackBg
                anchors.fill: parent
                radius: Math.max(0, outerBorder.radius - (outerBorder.border.width / 2))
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
                    maskSource: Rectangle {
                        width: staticImg.width
                        height: staticImg.height
                        radius: Math.max(0, outerBorder.radius - (outerBorder.border.width / 2))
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
                    maskSource: Rectangle {
                        width: photoImage.width
                        height: photoImage.height
                        radius: Math.max(0, outerBorder.radius - (outerBorder.border.width / 2))
                    }
                }
            }

            Item {
                id: overlayContainer
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 14
                height: 76
                visible: {
                    let entry = Config.options.background.widgets[root.configEntryName];
                    return entry && entry.showOverlay !== undefined ? entry.showOverlay : true;
                }

                Rectangle {
                    anchors.fill: parent
                    radius: Appearance.rounding.windowRounding
                    color: ColorUtils.applyAlpha(WidgetColorScheme.cardBgColor, 0.75)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 2

                        StyledText {
                            text: (root.currentData && root.currentData.wDesc) ? root.currentData.wDesc : Translation.tr("Clear Sky")
                            color: root.textColorOnBg
                            font.pixelSize: Appearance.font.pixelSize.large
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        StyledText {
                            text: {
                                const humidity = (root.currentData && root.currentData.humidity !== undefined) ? String(root.currentData.humidity) : "";
                                const city = (root.currentData && root.currentData.city) ? root.currentData.city : "";
                                if (humidity && city) {
                                    return Translation.tr("Humidity %1% in %2").arg(humidity).arg(city);
                                } else if (city) {
                                    return city;
                                } else if (humidity) {
                                    return Translation.tr("Humidity %1%").arg(humidity);
                                }
                                return "";
                            }
                            color: root.subtextColorOnBg
                            font.pixelSize: Appearance.font.pixelSize.smaller
                            font.weight: Font.Normal
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 48
                        radius: width / 2
                        color: WidgetColorScheme.innerShapeColor

                        StyledText {
                            anchors.centerIn: parent
                            text: (root.currentData && root.currentData.temp) ? root.currentData.temp.replace("°C", "°").replace("°F", "°") : "--°"
                            color: WidgetColorScheme.textColorOnBg
                            font.pixelSize: Appearance.font.pixelSize.normal
                            font.weight: Font.Bold
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 48
                        Layout.preferredHeight: 48
                        radius: width / 2
                        color: Appearance.colors.colPrimary

                        MaterialSymbol {
                            anchors.centerIn: parent
                            text: WeatherIcons.getMaterialSymbol(root.currentData?.wCode ?? 113)
                            fill: 1
                            color: WidgetColorScheme.accentColor
                            iconSize: 26
                        }
                    }
                }
            }
        }
    }

    PhotoDropArea {
        anchors.fill: outerBorder
        entryName: root.configEntryName
        instanceId: root.widgetInstance?.id ?? ""
        radius: outerBorder.radius
    }
}
