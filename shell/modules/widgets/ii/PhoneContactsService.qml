pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    readonly property var contacts: []

    function openDialer(n: string): void {}
    function composeSms(n: string): void {}
}
