import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.controls
import qs.components.misc
import qs.components.filedialog
import qs.services
import qs.utils
import qs.i18n

// Agenda (ex-"Calendar Agenda/Next Event" do ii): data de hoje e os próximos eventos do
// Google Agenda (até 30 dias; o que já acabou some).
Cartao {
    id: root

    readonly property var proximos: {
        const hoje = Qt.formatDate(Time.date, "yyyy-MM-dd");
        const amanha = Qt.formatDate(new Date(Time.date.getTime() + 86400000), "yyyy-MM-dd");
        const limite = Qt.formatDate(new Date(Time.date.getTime() + 30 * 86400000), "yyyy-MM-dd");
        const agora = Date.now();
        const lista = [];
        for (const dia of GoogleCalendar.events ?? []) {
            if (dia.day < hoje || dia.day > limite)
                continue;
            const d = new Date(dia.day + "T00:00:00");
            const quando = dia.day === hoje ? Tr.tr("Hoje") : dia.day === amanha ? Tr.tr("Amanhã") : d.toLocaleDateString(Tr.locale, "ddd, d MMM");
            for (const t of dia.allDay ?? [])
                lista.push({ titulo: t, quando, hora: "", hoje: dia.day === hoje });
            for (const e of dia.events ?? []) {
                const ini = new Date(e.start);
                const fim = new Date(e.end ?? e.start);
                if (!isNaN(fim.getTime()) && fim.getTime() < agora)
                    continue;
                lista.push({ titulo: e.title ?? e.summary ?? "", quando, hora: isNaN(ini.getTime()) ? "" : Qt.formatTime(ini, "hh:mm"), hoje: dia.day === hoje });
            }
            if (lista.length >= 4)
                break;
        }
        return lista.slice(0, 4);
    }

    implicitWidth: 380
    implicitHeight: col.implicitHeight + Tokens.padding.large * 2

    Ref {
        service: Time
    }

    ColumnLayout {
        id: col

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.small

        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.small
            spacing: Tokens.spacing.medium

            StyledText {
                text: Time.format("d")
                color: Colours.palette.m3primary
                font: Tokens.font.headline.medium
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                StyledText {
                    Layout.fillWidth: true
                    text: Time.format("dddd")
                    font: Tokens.font.title.small
                    elide: Text.ElideRight
                }

                StyledText {
                    Layout.fillWidth: true
                    text: Time.format("MMMM yyyy")
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.body.small
                }
            }

            MaterialIcon {
                text: "event_upcoming"
                color: Colours.palette.m3primary
                fontStyle: Tokens.font.icon.medium
            }
        }

        Repeater {
            model: root.proximos

            StyledRect {
                id: ev

                required property var modelData

                Layout.fillWidth: true
                implicitHeight: evRow.implicitHeight + Tokens.padding.small * 2
                radius: Tokens.rounding.medium
                color: Colours.tPalette.m3surfaceContainerHigh

                RowLayout {
                    id: evRow

                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: Tokens.padding.medium
                    anchors.rightMargin: Tokens.padding.medium
                    spacing: Tokens.spacing.medium

                    StyledRect {
                        implicitWidth: 4
                        implicitHeight: 32
                        radius: 2
                        color: ev.modelData.hoje ? Colours.palette.m3primary : Colours.palette.m3tertiary
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: ev.modelData.titulo
                            font: Tokens.font.body.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: ev.modelData.hora ? `${ev.modelData.quando} · ${ev.modelData.hora}` : `${ev.modelData.quando} · ${Tr.tr("dia todo")}`
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }

        StyledText {
            visible: root.proximos.length === 0
            text: GoogleCalendar.loaded ? Tr.tr("Nada na agenda nos próximos dias") : Tr.tr("Agenda não configurada")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.small
        }
    }
}
