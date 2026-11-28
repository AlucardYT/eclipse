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
            text: Tr.trCtx("Ligado", "show notifications over fullscreen apps")
            icon: "notifications"
        },
        MenuItem {
            text: Tr.trCtx("Desligado", "show notifications over fullscreen apps")
            icon: "notifications_off"
        }
    ]

    // Toast fullscreen visibility, mapped to GlobalConfig.utilities.toasts.fullscreen
    readonly property list<MenuItem> toastFullscreenItems: [
        MenuItem {
            text: Tr.trCtx("Desligado", "show toasts over fullscreen apps")
            icon: "notifications_off"
        },
        MenuItem {
            text: Tr.trCtx("Importante", "show toasts over fullscreen apps: important ones only")
            icon: "priority_high"
        },
        MenuItem {
            text: Tr.trCtx("Ligado", "show toasts over fullscreen apps")
            icon: "notifications"
        }
    ]
    readonly property list<string> toastFullscreenValues: ["off", "important", "all"]

    title: Tr.tr("Notificações")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // Notifications
        SectionHeader {
            first: true
            text: Tr.tr("Notificações")
        }

        SelectRow {
            first: true
            label: Tr.tr("Mostrar em tela cheia")
            subtext: Tr.tr("Se as notificações aparecem sobre apps em tela cheia")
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
            text: Tr.tr("Expirar automaticamente")
            subtext: Tr.tr("Fechar notificações quando o tempo acabar")
            configNode: root.targetConfig.notifs
            propertyName: "expire"
            checked: root.targetConfig.notifs.expire
            onToggled: {
                root.targetConfig.notifs.expire = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Abrir expandido")
            subtext: Tr.tr("Mostrar notificações expandidas por padrão")
            configNode: root.targetConfig.notifs
            propertyName: "openExpanded"
            checked: root.targetConfig.notifs.openExpanded
            onToggled: {
                root.targetConfig.notifs.openExpanded = checked;
                root.targetConfig.save();
            }
        }

        StepperRow {
            label: Tr.tr("Tempo padrão")
            subtext: Tr.tr("Tempo até a notificação sumir (ms)")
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
            label: Tr.tr("Quantidade na prévia do grupo")
            subtext: Tr.tr("Notificações exibidas por grupo antes de recolher")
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
            text: Tr.tr("Avisos")
        }

        SelectRow {
            first: true
            label: Tr.tr("Mostrar em tela cheia")
            subtext: Tr.tr("Se os avisos aparecem sobre apps em tela cheia")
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
            label: Tr.tr("Avisos visíveis")
            subtext: Tr.tr("Máximo de avisos exibidos ao mesmo tempo")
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
            text: Tr.tr("Transparência dos avisos")
            subtext: Tr.tr("Aplicar transparência e desfoque nos avisos")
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
            label: Tr.tr("Transparência base")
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
            text: Tr.tr("Agenda")
        }

        ToggleRow {
            first: true
            last: !GoogleCalendar.lembretesAtivos
            text: Tr.tr("Lembretes dos eventos")
            subtext: Tr.tr("Avisar antes dos eventos do Google Agenda")
            checked: GoogleCalendar.lembretesAtivos
            onToggled: GoogleCalendar.definirLembrete("ativo", checked)
        }

        StepperRow {
            visible: GoogleCalendar.lembretesAtivos
            label: Tr.tr("Minutos antes")
            subtext: Tr.tr("0 = só na hora do evento")
            value: GoogleCalendar.minutosAntes
            from: 0
            to: 120
            stepSize: 5
            onMoved: v => GoogleCalendar.definirLembrete("minutosAntes", Math.round(v))
        }

        ToggleRow {
            visible: GoogleCalendar.lembretesAtivos
            text: Tr.tr("Avisar quando começar")
            checked: GoogleCalendar.avisarNoInicio
            onToggled: GoogleCalendar.definirLembrete("noInicio", checked)
        }

        ToggleRow {
            visible: GoogleCalendar.lembretesAtivos
            last: !GoogleCalendar.resumoDoDia
            text: Tr.tr("Resumo do dia")
            subtext: Tr.tr("Uma notificação com os eventos de hoje")
            checked: GoogleCalendar.resumoDoDia
            onToggled: GoogleCalendar.definirLembrete("resumoDoDia", checked)
        }

        TextFieldRow {
            visible: GoogleCalendar.lembretesAtivos && GoogleCalendar.resumoDoDia
            last: true
            smallField: true
            label: Tr.tr("Hora do resumo")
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
            text: Tr.tr("Eventos de aviso")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Mudanças no carregamento")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "chargingChanged"
            checked: root.targetConfig.utilities.toasts.chargingChanged
            onToggled: {
                root.targetConfig.utilities.toasts.chargingChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mudanças no modo jogo")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "gameModeChanged"
            checked: root.targetConfig.utilities.toasts.gameModeChanged
            onToggled: {
                root.targetConfig.utilities.toasts.gameModeChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mudanças no Não perturbe")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "dndChanged"
            checked: root.targetConfig.utilities.toasts.dndChanged
            onToggled: {
                root.targetConfig.utilities.toasts.dndChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mudanças na saída de áudio")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "audioOutputChanged"
            checked: root.targetConfig.utilities.toasts.audioOutputChanged
            onToggled: {
                root.targetConfig.utilities.toasts.audioOutputChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mudanças na entrada de áudio")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "audioInputChanged"
            checked: root.targetConfig.utilities.toasts.audioInputChanged
            onToggled: {
                root.targetConfig.utilities.toasts.audioInputChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mudanças no Caps Lock")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "capsLockChanged"
            checked: root.targetConfig.utilities.toasts.capsLockChanged
            onToggled: {
                root.targetConfig.utilities.toasts.capsLockChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mudanças no Num Lock")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "numLockChanged"
            checked: root.targetConfig.utilities.toasts.numLockChanged
            onToggled: {
                root.targetConfig.utilities.toasts.numLockChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mudanças no layout do teclado")
            configNode: root.targetConfig.utilities.toasts
            propertyName: "kbLayoutChanged"
            checked: root.targetConfig.utilities.toasts.kbLayoutChanged
            onToggled: {
                root.targetConfig.utilities.toasts.kbLayoutChanged = checked;
                root.targetConfig.save();
            }
        }

        ToggleRow {
            text: Tr.tr("Mudanças na VPN")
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
            text: Tr.tr("Tocando agora")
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
