import "center"
import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

Item {
    id: root

    required property var lock
    required property real lockHeight
    property bool isPortrait: false
    // prévia no editor: sem PAM nem sessão de bloqueio, a senha vira uma pílula parada
    property bool previa: false

    readonly property real centerScale: Math.min(1, root.lockHeight / 1440)
    readonly property int centerWidth: Tokens.sizes.lock.centerWidth * centerScale

    Layout.preferredWidth: isPortrait ? implicitWidth : centerWidth
    Layout.fillWidth: false
    Layout.fillHeight: true

    implicitWidth: layoutLoader.item?.implicitWidth ?? 0
    implicitHeight: layoutLoader.item?.implicitHeight ?? 0

    Loader {
        id: layoutLoader

        anchors.fill: parent
        focus: true
        sourceComponent: root.isPortrait ? portraitComp : landscapeComp
    }

    Component {
        id: landscapeComp

        ColumnLayout {
            spacing: Tokens.spacing.largeIncreased

            Clock {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Tokens.padding.large
                centerScale: root.centerScale
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: Time.format(Tr.trCtx("dddd • d MMM", "date format")).toUpperCase()
                color: Colours.palette.m3onSurface
                font: Tokens.font.title.builders.medium.weight(Font.DemiBold).build()
            }

            ProfilePic {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Tokens.spacing.extraExtraLarge * root.centerScale
                Layout.bottomMargin: Tokens.spacing.extraLarge * root.centerScale
                centerWidth: root.centerWidth
            }

            Loader {
                Layout.alignment: Qt.AlignHCenter
                // a senha precisa do foco do teclado (o Loader é um FocusScope)
                focus: true
                sourceComponent: root.previa ? senhaPrevia : senhaReal
            }

            Loader {
                Layout.fillWidth: true
                active: !root.previa
                sourceComponent: StateMessage {
                    pam: root.lock.pam
                }
            }
        }
    }

    Component {
        id: portraitComp

        Item {
            implicitWidth: grid.implicitWidth
            implicitHeight: grid.implicitHeight

            GridLayout {
                id: grid
                anchors.centerIn: parent
                columns: 2
                columnSpacing: Tokens.spacing.largeIncreased * 3
                rowSpacing: Tokens.spacing.largeIncreased

                ProfilePic {
                    id: pPic
                    Layout.alignment: Qt.AlignHCenter
                    Layout.bottomMargin: Tokens.spacing.extraLarge * root.centerScale
                    centerWidth: root.centerWidth
                }

                ColumnLayout {
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter
                    spacing: Tokens.spacing.largeIncreased

                    Clock {
                        Layout.alignment: Qt.AlignHCenter
                        centerScale: root.centerScale
                    }

                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: Time.format(Tr.trCtx("dddd • d MMM", "date format")).toUpperCase()
                        color: Colours.palette.m3onSurface
                        font: Tokens.font.title.builders.medium.weight(Font.DemiBold).build()
                    }
                }

                Item {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: pPic.width
                    implicitHeight: pInput.implicitHeight

                    Loader {
                        id: pInput
                        anchors.horizontalCenter: parent.horizontalCenter
                        focus: true
                        sourceComponent: root.previa ? senhaPrevia : senhaReal
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Loader {
                    Layout.columnSpan: 2
                    Layout.fillWidth: true
                    active: !root.previa
                    sourceComponent: StateMessage {
                        pam: root.lock.pam
                    }
                }
            }
        }
    }

    Component {
        id: senhaReal

        PasswordInput {
            centerScale: Math.max(0.8, root.centerScale)
            centerWidth: root.centerWidth
            lock: root.lock
        }
    }

    // a pílula da senha na prévia: mesma cor, altura e raio, com o texto de espera
    Component {
        id: senhaPrevia

        StyledRect {
            implicitWidth: Math.min(root.centerWidth, textoSenha.implicitWidth + 120)
            implicitHeight: 52
            radius: Tokens.rounding.full
            color: Colours.tPalette.m3surfaceContainer

            MaterialIcon {
                anchors.left: parent.left
                anchors.leftMargin: Tokens.padding.large
                anchors.verticalCenter: parent.verticalCenter
                text: "lock"
                color: Colours.palette.m3onSurfaceVariant
            }

            StyledText {
                id: textoSenha

                anchors.centerIn: parent
                text: Tr.tr("Digite sua senha")
                color: Colours.palette.m3outline
                font: Tokens.font.body.medium
            }

            StyledRect {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: 40
                implicitHeight: 40
                radius: Tokens.rounding.full
                color: Colours.palette.m3primary

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "arrow_forward"
                    color: Colours.palette.m3onPrimary
                }
            }
        }
    }
}
