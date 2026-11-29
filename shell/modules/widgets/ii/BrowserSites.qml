pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property int revision: 0

    function faviconFor(url: string): string {
        return "";
    }
}
