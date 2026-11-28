pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import M3Shapes
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.misc
import qs.components.widgets
import qs.services
import qs.utils
import qs.i18n

// Semana: os 7 dias em chips, hoje largo e preenchido (ex-"Week Strip" do ii).
Cartao {
    id: root

    readonly property var dias: {
        const hoje = Time.date;
        const ini = new Date(hoje.getFullYear(), hoje.getMonth(), hoje.getDate() - hoje.getDay());
        const r = [];
        for (let i = 0; i < 7; i++) {
            const d = new Date(ini.getFullYear(), ini.getMonth(), ini.getDate() + i);
            r.push({ letra: d.toLocaleDateString(Tr.locale, "ddd").replace(".", ""), dia: d.getDate(), hoje: d.toDateString() === hoje.toDateString() });
        }
        return r;
    }

    implicitWidth: linha.implicitWidth + Tokens.padding.medium * 2
    implicitHeight: linha.implicitHeight + Tokens.padding.medium * 2
    radius: Tokens.rounding.full

    Ref {
        service: Time
    }

    Row {
        id: linha

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        Repeater {
            model: root.dias

            StyledRect {
                id: chip

                required property var modelData

                width: modelData.hoje ? 92 : 48
                height: 56
                radius: Tokens.rounding.full
                color: modelData.hoje ? Colours.palette.m3primary : Colours.tPalette.m3surfaceContainerHigh

                Column {
                    anchors.centerIn: parent
                    spacing: -2

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: chip.modelData.letra
                        color: chip.modelData.hoje ? Colours.palette.m3onPrimary : Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.label.medium
                    }

                    StyledText {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: chip.modelData.dia
                        color: chip.modelData.hoje ? Colours.palette.m3onPrimary : Colours.palette.m3onSurface
                        font: Tokens.font.title.small
                    }
                }
            }
        }
    }
}
