import QtQuick
import QtQuick.Layouts
import Eclipse.Config
import Eclipse.I18n
import qs.components.controls
import qs.services
import qs.modules.nexus.common
import qs.i18n

PageBase {
    id: root

    // Notification fullscreen visibility, ordered to match config::NotifsFullscreen (On, Off)
    readonly property list<MenuItem> notifFullscreenItems: [
        MenuItem {
            text: Tr.trCtx("On", "show notifications over fullscreen apps")
            icon: "notifications"
        },
        MenuItem {
            text: Tr.trCtx("Off", "show notifications over fullscreen apps")
            icon: "notifications_off"
        }
    ]

    // Toast fullscreen visibility, mapped to GlobalConfig.utilities.toasts.fullscreen
    readonly property list<MenuItem> toastFullscreenItems: [
        MenuItem {
            text: Tr.trCtx("Off", "show toasts over fullscreen apps")
            icon: "notifications_off"
        },
        MenuItem {
            text: Tr.trCtx("Important", "show toasts over fullscreen apps: important ones only")
            icon: "priority_high"
        },
        MenuItem {
            text: Tr.trCtx("On", "show toasts over fullscreen apps")
            icon: "notifications"
        }
    ]
    readonly property list<string> toastFullscreenValues: ["off", "important", "all"]

    title: Tr.tr("Notifications")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Notifications
        SectionHeader {
            first: true
            text: Tr.tr("Notifications")
        }

        SelectRow {
            first: true
            label: Tr.tr("Show in fullscreen")
            subtext: Tr.tr("Whether notifications appear over fullscreen apps")
            configNode: root.targetConfig.notifs
            propertyName: "fullscreen"
            menuItems: root.notifFullscreenItems
            active: root.notifFullscreenItems[Math.max(0, Math.min(1, root.targetConfig.notifs.fullscreen))] // enum On=0, Off=1
            onSelected: item => {
                root.targetConfig.notifs.fullscreen = root.notifFullscreenItems.indexOf(item);
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Expire automatically")
            subtext: Tr.tr("Dismiss notifications after their timeout")
            configNode: root.targetConfig.notifs
            propertyName: "expire"
            checked: root.targetConfig.notifs.expire
            onToggled: {
                root.targetConfig.notifs.expire = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Open expanded")
            subtext: Tr.tr("Show notifications expanded by default")
            configNode: root.targetConfig.notifs
            propertyName: "openExpanded"
            checked: root.targetConfig.notifs.openExpanded
            onToggled: {
                root.targetConfig.notifs.openExpanded = checked;
                root.targetConfig.save();
            }
        }

        StepperRow {
            label: Tr.tr("Default timeout")
            subtext: Tr.tr("Time before a notification dismisses (ms)")
            configNode: root.targetConfig.notifs
            propertyName: "defaultExpireTimeout"
            value: root.targetConfig.notifs.defaultExpireTimeout
            from: 1000
            to: 60000
            stepSize: 500
            onMoved: v => {
                root.targetConfig.notifs.defaultExpireTimeout = Math.round(v);
                root.targetConfig.save();
            }
        }

        StepperRow {
            last: true
            label: Tr.tr("Group preview count")
            subtext: Tr.tr("Notifications shown per group before collapsing")
            configNode: root.targetConfig.notifs
            propertyName: "groupPreviewNum"
            value: root.targetConfig.notifs.groupPreviewNum
            from: 1
            to: 10
            stepSize: 1
            onMoved: v => {
                root.targetConfig.notifs.groupPreviewNum = Math.round(v);
                root.targetConfig.save();
            }
        }

        // Toasts
        SectionHeader {
            text: Tr.tr("Toasts")
        }

        SelectRow {
            first: true
            label: Tr.tr("Show in fullscreen")
            subtext: Tr.tr("Whether toasts appear over fullscreen apps")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "fullscreen"
            menuItems: root.toastFullscreenItems
            active: root.toastFullscreenItems[Math.max(0, root.toastFullscreenValues.indexOf(root.targetConfig.utilities.toasts.fullscreen))]
            onSelected: item => {
                root.targetConfig.utilities.toasts.fullscreen = root.toastFullscreenValues[root.toastFullscreenItems.indexOf(item)];
                root.targetConfig.save();
            }
        }

        StepperRow {
            label: Tr.tr("Visible toasts")
            subtext: Tr.tr("Maximum number of toasts shown at once")
            configNode: root.targetConfig.utilities
            propertyName: "maxToasts"
            value: root.targetConfig.utilities.maxToasts
            from: 1
            to: 10
            stepSize: 1
            onMoved: v => {
                root.targetConfig.utilities.maxToasts = Math.round(v);
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Toast transparency")
            subtext: Tr.tr("Apply transparency and blur to toast notifications")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "transparency"
            checked: root.targetConfig.utilities.toasts.transparency
            onToggled: {
                root.targetConfig.utilities.toasts.transparency = checked;
                root.targetConfig.save();
            }
        }

        SliderRow {
            last: true
            label: Tr.tr("Base transparency")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "transparencyBase"
            valueLabel: Math.round(value * 100) + "%"
            value: root.targetConfig.utilities.toasts.transparencyBase
            enabled: root.targetConfig.utilities.toasts.transparency
            onMoved: v => {
                root.targetConfig.utilities.toasts.transparencyBase = v;
                root.targetConfig.save();
            }
        }

        // Lembretes do Google Agenda (services/GoogleCalendar.qml)
        SectionHeader {
            text: Tr.tr("Events")
        }

        ToggleRow {
            first: true
            last: !GoogleCalendar.lembretesAtivos
            text: Tr.tr("Event reminders")
            subtext: Tr.tr("Notify before Google Calendar events")
            checked: GoogleCalendar.lembretesAtivos
            onToggled: GoogleCalendar.definirLembrete("ativo", checked)
        }

        StepperRow {
            visible: GoogleCalendar.lembretesAtivos
            label: Tr.tr("Minutes before")
            subtext: Tr.tr("0 = at start time")
            value: GoogleCalendar.minutosAntes
            from: 0
            to: 120
            stepSize: 5
            onMoved: v => GoogleCalendar.definirLembrete("minutosAntes", Math.round(v))
        }

        ToggleRow {
            visible: GoogleCalendar.lembretesAtivos
            text: Tr.tr("Notify at start")
            checked: GoogleCalendar.avisarNoInicio
            onToggled: GoogleCalendar.definirLembrete("noInicio", checked)
        }

        ToggleRow {
            visible: GoogleCalendar.lembretesAtivos
            last: !GoogleCalendar.resumoDoDia
            text: Tr.tr("Daily summary")
            subtext: Tr.tr("One notification with today's events")
            checked: GoogleCalendar.resumoDoDia
            onToggled: GoogleCalendar.definirLembrete("resumoDoDia", checked)
        }

        TextFieldRow {
            visible: GoogleCalendar.lembretesAtivos && GoogleCalendar.resumoDoDia
            last: true
            smallField: true
            label: Tr.tr("Summary time")
            value: GoogleCalendar.horaResumo
            placeholderText: "09:00"
            maximumLength: 5
            validator: RegularExpressionValidator {
                regularExpression: /^([01]?\d|2[0-3]):[0-5]\d$/
            }
            onEditingFinished: v => {
                if (/^([01]?\d|2[0-3]):[0-5]\d$/.test(v))
                    GoogleCalendar.definirLembrete("horaResumo", v.padStart(5, "0"));
            }
        }

        // Toast events
        SectionHeader {
            text: Tr.tr("Toast events")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Charging changes")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "chargingChanged"
            checked: root.targetConfig.utilities.toasts.chargingChanged
            onToggled: {
                root.targetConfig.utilities.toasts.chargingChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Game mode changes")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "gameModeChanged"
            checked: root.targetConfig.utilities.toasts.gameModeChanged
            onToggled: {
                root.targetConfig.utilities.toasts.gameModeChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Do not disturb changes")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "dndChanged"
            checked: root.targetConfig.utilities.toasts.dndChanged
            onToggled: {
                root.targetConfig.utilities.toasts.dndChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Audio output changes")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "audioOutputChanged"
            checked: root.targetConfig.utilities.toasts.audioOutputChanged
            onToggled: {
                root.targetConfig.utilities.toasts.audioOutputChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Audio input changes")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "audioInputChanged"
            checked: root.targetConfig.utilities.toasts.audioInputChanged
            onToggled: {
                root.targetConfig.utilities.toasts.audioInputChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Caps lock changes")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "capsLockChanged"
            checked: root.targetConfig.utilities.toasts.capsLockChanged
            onToggled: {
                root.targetConfig.utilities.toasts.capsLockChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Num lock changes")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "numLockChanged"
            checked: root.targetConfig.utilities.toasts.numLockChanged
            onToggled: {
                root.targetConfig.utilities.toasts.numLockChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Keyboard layout changes")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "kbLayoutChanged"
            checked: root.targetConfig.utilities.toasts.kbLayoutChanged
            onToggled: {
                root.targetConfig.utilities.toasts.kbLayoutChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("VPN changes")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "vpnChanged"
            checked: root.targetConfig.utilities.toasts.vpnChanged
            onToggled: {
                root.targetConfig.utilities.toasts.vpnChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            last: true
            text: Tr.tr("Now playing")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "nowPlaying"
            checked: root.targetConfig.utilities.toasts.nowPlaying
            onToggled: {
                root.targetConfig.utilities.toasts.nowPlaying = checked;
                root.targetConfig.save();
            }
        }
    }
}
