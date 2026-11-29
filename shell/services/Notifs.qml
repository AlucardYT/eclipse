pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import Eclipse
import Eclipse.Config
import Eclipse.I18n
import qs.components.misc
import qs.services
import qs.utils
import qs.i18n

Singleton {
    id: root

    property list<NotifData> list: []
    readonly property list<NotifData> notClosed: list.filter(n => !n.closed)
    readonly property list<NotifData> popups: list.filter(n => n.popup)
    property alias dnd: props.dnd

    property bool loaded

    // Histórico limitado: no máximo 100 notificações e nenhuma com mais de 7 dias
    // (havia 176 guardadas, cada uma um objeto vivo com timers e bindings)
    readonly property int maxHistory: 100
    readonly property real maxAgeMs: 7 * 24 * 3600 * 1000

    function prune(): void {
        const now = Date.now();
        const old = [];
        let kept = 0;
        for (const n of root.list) {
            if (n.closed)
                continue;
            kept++;
            if (!n.popup && (kept > root.maxHistory || now - n.time.getTime() > root.maxAgeMs))
                old.push(n);
        }
        for (const n of old)
            n.close();
    }

    function hasFullscreen(): bool {
        for (const monitor of Hypr.monitors.values) {
            if (monitor?.activeWorkspace?.toplevels.values.some(t => t.lastIpcObject.fullscreen > 1))
                return true;
        }
        return false;
    }

    function shouldShowPopup(): bool {
        if (props.dnd || ShellState.anySidebarOpen())
            return false;
        if (GlobalConfig.notifs.fullscreen === NotifsFullscreen.Off && hasFullscreen())
            return false;
        return true;
    }

    function clear(): void {
        const toClose = [];
        for (let i = 0; i < root.list.length; i++)
            toClose.push(root.list[i]);
        for (let i = 0; i < toClose.length; i++)
            toClose[i].close();
    }

    function addCustomNotification(summary: string, body: string, appIcon: string, actions: list<var>, expanded: bool): NotifData {
        const notif = notifComp.createObject(root, {
            popup: root.shouldShowPopup(),
            resident: true,
            summary: summary,
            body: body,
            appIcon: appIcon,
            appName: "Quick Share",
            actions: actions,
            forceExpand: expanded ? true : false
        });
        root.list = [notif, ...root.list];
        root.prune();
        return notif;
    }

    onDndChanged: {
        if (!GlobalConfig.utilities.toasts.dndChanged)
            return;

        if (dnd)
            Toaster.toast(Tr.tr("Do not disturb enabled"), Tr.tr("Popup notifications are now disabled"), "do_not_disturb_on");
        else
            Toaster.toast(Tr.tr("Do not disturb disabled"), Tr.tr("Popup notifications are now enabled"), "do_not_disturb_off");
    }

    onListChanged: {
        if (loaded)
            saveTimer.restart();
    }

    Timer {
        id: saveTimer

        interval: 1000
        onTriggered: storage.setText(JSON.stringify(root.notClosed.map(n => ({
                    time: n.time,
                    id: n.id,
                    summary: n.summary,
                    body: n.body,
                    appIcon: n.appIcon,
                    appName: n.appName,
                    image: n.image,
                    expireTimeout: n.expireTimeout,
                    urgency: n.urgency,
                    resident: n.resident,
                    hasActionIcons: n.hasActionIcons,
                    actions: n.actions
                }))))
    }

    PersistentProperties {
        id: props

        property bool dnd

        reloadableId: "notifs"
    }

    NotificationServer {
        id: server

        keepOnReload: false
        actionsSupported: true
        bodyHyperlinksSupported: true
        bodyImagesSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: notif => {
            notif.tracked = true;

            const comp = notifComp.createObject(root, {
                popup: root.shouldShowPopup(),
                notification: notif
            });
            root.list = [comp, ...root.list];
            root.prune();

            if (!props.dnd && notif.appName !== "eclipse-cli" && !GlobalConfig.audio.sounds.disabledNotifApps.includes(notif.appName))
                Audio.playNotification();
        }
    }

    FileView {
        id: storage

        printErrors: false
        path: `${Paths.state}/notifs.json`
        onLoaded: {
            const all = JSON.parse(text());
            // Nem cria o que passou do limite (mais antigas que 7 dias ou além das 100 mais novas)
            const now = Date.now();
            const data = all.filter(n => !(now - new Date(n.time).getTime() > root.maxAgeMs))
                .sort((a, b) => new Date(b.time) - new Date(a.time))
                .slice(0, root.maxHistory);
            for (const notif of data) {
                const properties = Object.assign({}, notif);

                // Backwards compatibility for old notifications
                if (properties.notificationId === undefined && properties.id !== undefined)
                    properties.notificationId = properties.id;

                delete properties.id;
                root.list.push(notifComp.createObject(root, properties));
            }
            root.list.sort((a, b) => b.time - a.time);
            root.loaded = true;
            if (data.length < all.length)
                saveTimer.restart(); // regrava o arquivo já sem as antigas
        }
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound) {
                root.loaded = true;
                Qt.callLater(() => setText("[]"));
            }
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "clearNotifs"
        description: "Clear all notifications"
        onPressed: root.clear()
    }

    IpcHandler {
        function clear(): void {
            root.clear();
        }

        function isDndEnabled(): bool {
            return props.dnd;
        }

        function toggleDnd(): void {
            props.dnd = !props.dnd;
        }

        function enableDnd(): void {
            props.dnd = true;
        }

        function disableDnd(): void {
            props.dnd = false;
        }

        target: "notifs"
    }

    Component {
        id: notifComp

        NotifData {}
    }
}
