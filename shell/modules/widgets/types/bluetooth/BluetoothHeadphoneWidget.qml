import QtQuick
import QtQuick.Layouts
import Qt5Compat.GraphicalEffects

import qs.services
import qs.modules.widgets.ii

AbstractBackgroundWidget {
    id: root

    configEntryName: "bluetooth_headphone"

    readonly property bool halfSize: Config.options.background.widgets.bluetooth_headphone.halfSize ?? true

    implicitWidth: halfSize ? 120 : 240
    implicitHeight: halfSize ? 240 : 492

    readonly property var activeDevices: BluetoothStatus.connectedDevices
    readonly property var primaryDevice: activeDevices.length > 0 ? activeDevices[0] : null
    readonly property bool isConnected: primaryDevice !== null
    readonly property real batteryLevel: (primaryDevice && primaryDevice.batteryAvailable) ? (primaryDevice.battery ?? 0.8) : 0.8
    readonly property int batteryPercent: Math.round(batteryLevel * 100)

    readonly property color cardBgColor: WidgetColorScheme.cardBgColor
    readonly property color textColorOnBg: WidgetColorScheme.textColorOnBg

    StyledRectangularShadow {
        id: bgShadow
        target: bgRect
        visible: Config.options.background.widgets.enableShadows ?? true
    }

    Rectangle {
        id: bgRect
        anchors.fill: parent
        color: WidgetColorScheme.tintBackground(root.cardBgColor)
        radius: Appearance.rounding.windowRounding

        layer.enabled: true
        layer.smooth: true
        layer.effect: OpacityMask {
            maskSource: Rectangle {
                width: bgRect.width
                height: bgRect.height
                radius: bgRect.radius
                antialiasing: true
            }
        }

        Item {
            id: container
            anchors.fill: parent

            Item {
                id: headphoneGroup
                anchors.fill: parent
                opacity: root.isConnected ? 1.0 : 0.35

                Behavior on opacity {
                    NumberAnimation { duration: 300 }
                }

                readonly property string headphoneImageSource: Qt.resolvedUrl("../../ii/assets/images/devices/pixel_headphone1.png")

                Item {
                    id: headphoneSourceItem
                    anchors.fill: parent
                    visible: false

                    Image {
                        source: headphoneGroup.headphoneImageSource
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        mipmap: true
                    }
                }

                Image {
                    source: headphoneGroup.headphoneImageSource
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    mipmap: true
                }

                FastBlur {
                    id: blurredHeadphoneSource
                    anchors.fill: parent
                    source: headphoneSourceItem
                    radius: 56
                    visible: false
                }

                OpacityMask {
                    anchors.fill: parent
                    source: blurredHeadphoneSource
                    maskSource: headphoneBottomBlurMask
                }

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.35; color: "transparent" }
                        GradientStop { position: 0.70; color: Qt.rgba(root.cardBgColor.r, root.cardBgColor.g, root.cardBgColor.b, 0.45) }
                        GradientStop { position: 1.0; color: Qt.rgba(root.cardBgColor.r, root.cardBgColor.g, root.cardBgColor.b, 0.90) }
                    }
                }

                Item {
                    id: headphoneBottomBlurMask
                    anchors.fill: parent
                    visible: false

                    LinearGradient {
                        anchors.fill: parent
                        start: Qt.point(0, 0)
                        end: Qt.point(0, parent.height)
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.0) }
                            GradientStop { position: 0.40; color: Qt.rgba(1, 1, 1, 0.0) }
                            GradientStop { position: 0.70; color: Qt.rgba(1, 1, 1, 0.80) }
                            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 1.0) }
                        }
                    }
                }
            }

            Item {
                id: percentageContainer
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: root.halfSize ? -8 : -16
                anchors.rightMargin: root.halfSize ? -8 : -16
                anchors.bottomMargin: root.halfSize ? -16 : -32
                height: root.halfSize ? 60 : 120
                visible: root.isConnected

                Item {
                    id: textSourceItem
                    anchors.fill: parent
                    visible: false

                    Text {
                        anchors.centerIn: parent
                        text: root.batteryPercent + "%"
                        color: root.textColorOnBg
                        font {
                            pixelSize: root.halfSize ? 50 : 100
                            weight: Font.Black
                            bold: true
                            family: "Google Sans Flex"
                            variableAxes: ({ "wght": 900, "ROND": 100 })
                        }
                    }
                }

                FastBlur {
                    id: textBlurTipSource
                    anchors.fill: parent
                    source: textSourceItem
                    radius: root.halfSize ? 24 : 48
                    visible: false
                }

                ShaderEffectSource {
                    anchors.fill: parent
                    sourceItem: textSourceItem
                    live: true
                }

                OpacityMask {
                    anchors.fill: parent
                    source: textBlurTipSource
                    maskSource: topRightTipMask
                }

                Item {
                    id: topRightTipMask
                    anchors.fill: parent
                    visible: false

                    LinearGradient {
                        anchors.fill: parent
                        start: Qt.point(parent.width * 0.3, 0)
                        end: Qt.point(parent.width, parent.height * 0.7)
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.0) }
                            GradientStop { position: 0.50; color: Qt.rgba(1, 1, 1, 0.0) }
                            GradientStop { position: 0.75; color: Qt.rgba(1, 1, 1, 0.75) }
                            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 1.0) }
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "transparent" }
                        GradientStop { position: 0.50; color: "transparent" }
                        GradientStop { position: 1.0; color: Qt.rgba(root.cardBgColor.r, root.cardBgColor.g, root.cardBgColor.b, 0.40) }
                    }
                }
            }
        }

        Canvas {
            id: shadowMaskCanvas
            x: -80
            y: -80
            width: bgRect.width + 160
            height: bgRect.height + 160
            visible: false

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = "black";
                ctx.beginPath();
                ctx.rect(0, 0, width, height);

                var rx = 80;
                var ry = 80;
                var rw = bgRect.width;
                var rh = bgRect.height;
                var r = Math.max(0, bgRect.radius - 8);

                ctx.moveTo(rx + r, ry);
                ctx.arcTo(rx, ry, rx, ry + r, r);
                ctx.lineTo(rx, ry + rh - r);
                ctx.arcTo(rx, ry + rh, rx + r, ry + rh, r);
                ctx.lineTo(rx + rw - r, ry + rh);
                ctx.arcTo(rx + rw, ry + rh, rx + rw, ry + rh - r, r);
                ctx.lineTo(rx + rw, ry + r);
                ctx.arcTo(rx + rw, ry, rx + rw - r, ry, r);
                ctx.lineTo(rx + r, ry);

                ctx.closePath();
                ctx.fill("evenodd");
            }

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
        }

        DropShadow {
            id: innerShadow
            x: -80
            y: -80
            width: shadowMaskCanvas.width
            height: shadowMaskCanvas.height
            source: shadowMaskCanvas
            radius: 24
            samples: 49
            color: Qt.rgba(0, 0, 0, 0.35)
            horizontalOffset: 0
            verticalOffset: 0
            visible: Config.options.background.widgets.enableInnerShadow ?? true
        }
    }
}
