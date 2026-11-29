pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import M3Shapes
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.misc
import qs.services
import qs.i18n

CaelCard {
    id: root

    readonly property var dayCount: {
        const todayDate = Time.date;
        const ini = new Date(todayDate.getFullYear(), todayDate.getMonth(), todayDate.getDate() - todayDate.getDay());
        const r = [];
        for (let i = 0; i < 7; i++) {
            const d = new Date(ini.getFullYear(), ini.getMonth(), ini.getDate() + i);
            r.push({ letter: d.toLocaleDateString(Tr.locale, "ddd").replace(".", ""), day: d.getDate(), todayDate: d.toDateString() === todayDate.toDateString() });
        }
        return r;
    }

    implicitWidth: row.implicitWidth + Tokens.padding.medium * 2
    implicitHeight: row.implicitHeight + Tokens.padding.medium * 2
    radius: Tokens.rounding.full

    Ref {
        service: Time
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        Repeater {
            model: root.dayCount

            StyledRect {
                id: chip

                required property var modelData

                width: modelData.todayDate ? 92 : 48
                height: 56
                radius: Tokens.rounding.full
                color: modelData.todayDate ? Colours.palette.m3primary : Colours.tPalette.m3surfaceContainerHigh

                Column {
                    anchors.centerIn: parent
                    spacing: -2

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: chip.modelData.letter
                        color: chip.modelData.todayDate ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.medium
                    }

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: chip.modelData.day
                        color: chip.modelData.todayDate ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                        font: Tokens.font.title.small
                    }
                }
            }
        }
    }
}
