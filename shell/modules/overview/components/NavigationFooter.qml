pragma ComponentBehavior: Bound

import QtQuick
import Eclipse.Config
import qs.components
import qs.services
import qs.i18n

Item {
    id: root

    implicitWidth: parent.width
    implicitHeight: flow.implicitHeight + Tokens.padding.small * 2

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
            label: Tr.tr("Navigate")
        }

        Hint {
            key: Tr.tr("Enter")
            label: Tr.tr("Go to workspace")
        }

        Hint {
            key: Tr.tr("Drag")
            label: Tr.tr("Move window")
        }

        Hint {
            key: Tr.tr("Middle click")
            label: Tr.tr("Close window")
        }

        Hint {
            icon: "touch_app"
            label: Tr.tr("4-finger gesture")
        }
    }
}
