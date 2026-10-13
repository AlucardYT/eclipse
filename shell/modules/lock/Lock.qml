pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.components.misc
import qs.services
import Caelestia.Config

Scope {
    id: scope

    property alias lock: lock
    // Sessão recém-iniciada: o próximo bloqueio é o do primeiro boot
    property bool introPending: false
    // Este bloqueio usa a tela de boot (só o primeiro depois de ligar); os outros, a clássica
    property bool specialActive: false
    property bool introActive: false
    // Pedido de bloqueio que chegou antes de saber se a sessão é nova
    property bool lockQueued: false

    function lockNow(): void {
        if (lock.locked)
            return;
        if (startupLockProc.running) {
            lockQueued = true;
            return;
        }
        specialActive = introPending && ShellExtras.firstBootLock;
        introActive = specialActive && ShellExtras.introEnabled;
        introPending = false;
        lock.locked = true;
        if (!specialActive)
            Audio.playLock();
    }

    WlSessionLock {
        id: lock

        signal unlock

        onUnlock: {
            if (scope.specialActive)
                Audio.playBootUnlock();
            else
                Audio.playUnlock();
        }

        onLockedChanged: {
            // a tela de bloqueio já cobre tudo: o wallpaper pode carregar por trás
            if (locked)
                ShellExtras.bootHold = false;
            if (!locked)
                Qt.callLater(() => {
                    scope.specialActive = false;
                    scope.introActive = false;
                });
        }

        surface: scope.specialActive ? bootSurface : classicSurface
    }

    Component {
        id: classicSurface

        LockSurface {
            lock: lock
            pam: pam
        }
    }

    Component {
        id: bootSurface

        BootLockSurface {
            lock: lock
            pam: pam
            playIntro: scope.introActive
        }
    }

    Pam {
        id: pam

        lock: lock
    }

    Loader {
        asynchronous: true
        active: true
        onLoaded: active = false

        // Force a load of a screencopy so the one in the lock works
        // My guess is the ICC backend loads async on first request, which if the lock is
        // the first request it fails to capture (because it's async and the compositor
        // refuses capture when locked)
        sourceComponent: ScreencopyView {
            captureSource: Quickshell.screens[0]
        }
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "lock"
        description: "Lock the current session"
        onPressed: scope.lockNow()
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "unlock"
        description: "Unlock the current session"
        onPressed: lock.unlock()
    }

    IpcHandler {
        function lock(): void {
            scope.lockNow();
        }

        // Testa o primeiro boot: intro + tela de boot (bloqueia a tela)
        function intro(): void {
            if (lock.locked)
                return;
            scope.introPending = true;
            scope.lockNow();
        }

        function unlock(): void {
            lock.unlock();
        }

        function isLocked(): bool {
            return lock.locked;
        }

        target: "lock"
    }

    Timer {
        id: startupLockTimer

        interval: 750
        onTriggered: {
            if (GlobalConfig.lock.lockOnStartup)
                scope.lockNow();
        }
    }

    Process {
        id: startupLockProc

        command: [
            "sh",
            "-c",
            "leader=$(loginctl show-session \"$XDG_SESSION_ID\" -p Leader --value 2>/dev/null); if [ -n \"$leader\" ]; then age=$(ps -o etimes= -p \"$leader\" | tr -d ' '); if [ -n \"$age\" ] && [ \"$age\" -lt 30 ]; then exit 0; else exit 1; fi; else age=$(awk '{print int($1)}' /proc/uptime); if [ -n \"$age\" ] && [ \"$age\" -lt 30 ]; then exit 0; else exit 1; fi; fi"
        ]
        onExited: code => {
            if (code === 0) {
                scope.introPending = true;
                // Primeiro boot: bloqueia na hora, antes do wallpaper/barra aparecerem
                // (o "sleep 2 && caelestia shell lock lock" do execs.lua vira no-op)
                if (ShellExtras.firstBootLock)
                    scope.lockQueued = true;
                else if (GlobalConfig.lock.lockOnStartup)
                    startupLockTimer.start();
            }
            if (!scope.lockQueued)
                ShellExtras.bootHold = false;
            if (scope.lockQueued) {
                scope.lockQueued = false;
                scope.lockNow();
            }
        }
    }

    Component.onCompleted: startupLockProc.running = true

    // Sem bloqueio logo após o login a intro não toca depois
    Timer {
        running: scope.introPending
        interval: 60000
        onTriggered: scope.introPending = false
    }
}

