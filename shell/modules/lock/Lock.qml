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
    property bool introPending: false
    property bool specialActive: false
    property bool introActive: false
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

    WlSessionLock {
        id: lock

        signal unlock

        onUnlock: Audio.playUnlock()

        onLockedChanged: {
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
            "[ \"$(loginctl show-session \"$XDG_SESSION_ID\" -p Service --value 2>/dev/null)\" = sddm ] && exit 1; leader=$(loginctl show-session \"$XDG_SESSION_ID\" -p Leader --value 2>/dev/null); if [ -n \"$leader\" ]; then age=$(ps -o etimes= -p \"$leader\" | tr -d ' '); if [ -n \"$age\" ] && [ \"$age\" -lt 30 ]; then exit 0; else exit 1; fi; else age=$(awk '{print int($1)}' /proc/uptime); if [ -n \"$age\" ] && [ \"$age\" -lt 30 ]; then exit 0; else exit 1; fi; fi"
        ]
        onExited: code => {
            if (code === 0) {
                scope.introPending = true;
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

    Timer {
        running: scope.introPending
        interval: 60000
        onTriggered: scope.introPending = false
    }
}

