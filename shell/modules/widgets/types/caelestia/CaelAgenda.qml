import QtQuick
import QtQuick.Layouts
import Quickshell
import Eclipse
import Eclipse.Config
import Eclipse.Services
import qs.components
import qs.components.misc
import qs.services
import qs.i18n

CaelCard {
    id: root

    readonly property var upcoming: {
        const todayDate = Qt.formatDate(Time.date, "yyyy-MM-dd");
        const tomorrow = Qt.formatDate(new Date(Time.date.getTime() + 86400000), "yyyy-MM-dd");
        const limit = Qt.formatDate(new Date(Time.date.getTime() + 30 * 86400000), "yyyy-MM-dd");
        const now = Date.now();
        const items = [];
        for (const day of GoogleCalendar.events ?? []) {
            if (day.day < todayDate || day.day > limit)
                continue;
            const d = new Date(day.day + "T00:00:00");
            const when = day.day === todayDate ? Tr.tr("Today") : day.day === tomorrow ? Tr.tr("Tomorrow") : d.toLocaleDateString(Tr.locale, "ddd, d MMM");
            for (const t of day.allDay ?? [])
                items.push({ title: t, when, time: "", todayDate: day.day === todayDate });
            for (const e of day.events ?? []) {
                const start = new Date(e.start);
                const end = new Date(e.end ?? e.start);
                if (!isNaN(end.getTime()) && end.getTime() < now)
                    continue;
                items.push({ title: e.title ?? e.summary ?? "", when, time: isNaN(start.getTime()) ? "" : Qt.formatTime(start, "hh:mm"), todayDate: day.day === todayDate });
            }
            if (items.length >= 4)
                break;
        }
        return items.slice(0, 4);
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
            model: root.upcoming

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
                        color: ev.modelData.todayDate ? Colours.palette.m3primary : Colours.palette.m3tertiary
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: ev.modelData.title
                            font: Tokens.font.body.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: ev.modelData.time ? `${ev.modelData.when} · ${ev.modelData.time}` : `${ev.modelData.when} · ${Tr.tr("all day")}`
                            color: Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.body.small
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }

        StyledText {
            visible: root.upcoming.length === 0
            text: GoogleCalendar.loaded ? Tr.tr("Nothing coming up") : Tr.tr("Calendar not set up")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.small
        }
    }
}
