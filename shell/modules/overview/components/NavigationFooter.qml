pragma ComponentBehavior: Bound

import QtQuick
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

Item {
    id: root

    component Hint: Row {
        id: hint

        property string icon
        property string key
        property string label

        spacing: icon ? Tokens.spacing.small : Tokens.spacing.extraSmall

        MaterialIcon {
            visible: hint.icon !== ""
            text: hint.icon
            fontStyle: Tokens.font.icon.medium
            color: Colours.palette.m3onSurfaceVariant
            anchors.verticalCenter: parent.verticalCenter
        }

        KeyHint {
            visible: hint.key !== ""
            text: hint.key
            anchors.verticalCenter: parent.verticalCenter
        }

        StyledText {
            text: hint.label
            font: Tokens.font.label.medium
            color: Colours.palette.m3onSurfaceVariant
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    implicitWidth: parent.width
    implicitHeight: flow.implicitHeight + Tokens.padding.small * 2

    Flow {
        id: flow

        readonly property real singleLineWidth: {
            let w = 0;
            let n = 0;
            for (const child of children) {
                if (child.visible && child.implicitWidth > 0) {
                    w += child.implicitWidth;
                    n++;
                }
            }
            return w + spacing * Math.max(0, n - 1);
        }

        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(singleLineWidth, root.width - Tokens.padding.large * 2)
        spacing: Tokens.spacing.large

        Hint {
            icon: "open_with"
            label: Tr.tr("Navegar")
        }

        Hint {
            key: Tr.tr("Enter")
            label: Tr.tr("Ir para a área de trabalho")
        }

        Hint {
            key: Tr.tr("Arrastar")
            label: Tr.tr("Mover janela")
        }

        Hint {
            key: Tr.tr("Clique do meio")
            label: Tr.tr("Fechar janela")
        }

        Hint {
            icon: "touch_app"
            label: Tr.tr("Gesto com 4 dedos")
        }
    }
}
