.pragma library

var MAIN_DEFAULT = ["fingerprint", "password", "confirm"];
var LEFT_DEFAULT = ["battery", "capsLock", "alarm", "weather", "keyboardLayout", "keepAwake", "mode"];
var RIGHT_DEFAULT = ["sleep", "power", "reboot"];

function defaultsFor(island) {
    if (island === "main") return MAIN_DEFAULT;
    if (island === "left") return LEFT_DEFAULT;
    return RIGHT_DEFAULT;
}

function reorderable(island, id) {
    return !(island === "main" && id === "password");
}

function hideable(island, id) {
    return island !== "main" && reorderable(island, id);
}

function orderedItems(stored, defaults) {
    var order = [];
    var count = stored && typeof stored.length === "number" ? stored.length : 0;
    for (var i = 0; i < count; i++) {
        var id = stored[i];
        if (defaults.indexOf(id) !== -1 && order.indexOf(id) === -1)
            order.push(id);
    }
    for (var d = 0; d < defaults.length; d++) {
        if (order.indexOf(defaults[d]) !== -1)
            continue;
        var at = 0;
        for (var p = d - 1; p >= 0; p--) {
            var prev = order.indexOf(defaults[p]);
            if (prev !== -1) {
                at = prev + 1;
                break;
            }
        }
        order.splice(at, 0, defaults[d]);
    }
    return order;
}

function storedOrder(moved, stored, defaults) {
    var result = moved.slice();
    var count = stored && typeof stored.length === "number" ? stored.length : 0;
    for (var i = 0; i < count; i++) {
        if (defaults.indexOf(stored[i]) === -1 && result.indexOf(stored[i]) === -1)
            result.push(stored[i]);
    }
    return result;
}
