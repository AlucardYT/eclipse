pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.components.misc
import qs.services
import Eclipse.Config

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

    function anyLocked(): bool {
        return lock.locked || bootLock.locked;
    }

    Binding {
        target: ShellState
        property: "telaBloqueada"
        value: lock.locked || bootLock.locked
    }

    function lockNow(quiet: bool): void {
        if (anyLocked())
            return;
        if (startupLockProc.running) {
            lockQueued = true;
            return;
        }
        specialActive = introPending && ShellExtras.firstBootLock;
        introActive = specialActive && ShellExtras.introEnabled;
        introPending = false;
        if (specialActive) {
            bootLock.locked = true;
        } else {
            lock.locked = true;
            if (!quiet)
                Audio.playLock();
        }
    }

    function unlockNow(): void {
        if (bootLock.locked)
            bootLock.unlock();
        else if (lock.locked)
            lock.unlock();
    }

    // Duas travas separadas: o WlSessionLock apaga o Component antigo quando
    // `surface` muda, então alternar entre boot/clássica deixava surface == null
    // ("Aborting lock") e o Super+L parava de funcionar depois do 1º boot.
    WlSessionLock {
        id: lock

        signal unlock

        onUnlock: Audio.playUnlock()

        onLockedChanged: {
            // a tela de bloqueio já cobre tudo: o wallpaper pode carregar por trás
            if (locked)
                ShellExtras.bootHold = false;
        }

        surface: Component {
            LockSurface {
                lock: lock
                pam: pam
            }
        }
    }

    WlSessionLock {
        id: bootLock

        signal unlock

        onUnlock: Audio.playBootUnlock()

        onLockedChanged: {
            if (locked)
                ShellExtras.bootHold = false;
            if (!locked)
                Qt.callLater(() => {
                    scope.specialActive = false;
                    scope.introActive = false;
                });
        }

        surface: Component {
            BootLockSurface {
                lock: bootLock
                pam: bootPam
                playIntro: scope.introActive
            }
        }
    }

    Pam {
        id: pam

        lock: lock
    }

    Pam {
        id: bootPam

        lock: bootLock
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
        onPressed: scope.lockNow(false)
    }

    // qmllint disable unresolved-type
    CustomShortcut {
        // qmllint enable unresolved-type
        name: "unlock"
        description: "Unlock the current session"
        onPressed: scope.unlockNow()
    }

    IpcHandler {
        function lock(): void {
            scope.lockNow(false);
        }

        // Testa o primeiro boot: intro + tela de boot (bloqueia a tela)
        function intro(): void {
            if (scope.anyLocked())
                return;
            scope.introPending = true;
            scope.lockNow(false);
        }

        function unlock(): void {
            scope.unlockNow();
        }

        function isLocked(): bool {
            return scope.anyLocked();
        }

        target: "lock"
    }

    Timer {
        id: startupLockTimer

        interval: 750
        onTriggered: {
            if (GlobalConfig.lock.lockOnStartup)
                scope.lockNow(false);
        }
    }

    Process {
        id: startupLockProc

        command: [
            "sh",
            "-c",
            // login pelo SDDM já pediu a senha: não conta como sessão nova (sem lock do boot)
            "[ \"$(loginctl show-session \"$XDG_SESSION_ID\" -p Service --value 2>/dev/null)\" = sddm ] && exit 1; leader=$(loginctl show-session \"$XDG_SESSION_ID\" -p Leader --value 2>/dev/null); if [ -n \"$leader\" ]; then age=$(ps -o etimes= -p \"$leader\" | tr -d ' '); if [ -n \"$age\" ] && [ \"$age\" -lt 30 ]; then exit 0; else exit 1; fi; else age=$(awk '{print int($1)}' /proc/uptime); if [ -n \"$age\" ] && [ \"$age\" -lt 30 ]; then exit 0; else exit 1; fi; fi"
        ]
        onExited: code => {
            if (code === 0) {
                scope.introPending = true;
                // Primeiro boot: bloqueia na hora, antes do wallpaper/barra aparecerem
                // (o "sleep 2 && eclipse shell lock lock" do execs.lua vira no-op)
                if (ShellExtras.firstBootLock)
                    scope.lockQueued = true;
                else if (GlobalConfig.lock.lockOnStartup)
                    startupLockTimer.start();
            }
            if (!scope.lockQueued)
                ShellExtras.bootHold = false;
            if (scope.lockQueued) {
                scope.lockQueued = false;
                scope.lockNow(false);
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

