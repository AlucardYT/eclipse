.pragma library

var _fresh = [];
var _pending = [];

function _clearFresh() {
    _fresh = [];
}

function _flush() {
    const pending = _pending;
    _pending = [];
    for (let i = 0; i < pending.length; ++i)
        layout(pending[i], true);
}

function _assign(run, settle) {
    for (let i = 0; i < run.length; ++i) {
        const position = run[i].groupPosition;
        if (!position || !position.enabled)
            continue;
        const previous = i > 0 ? run[i - 1] : null;
        const next = i < run.length - 1 ? run[i + 1] : null;
        if (position.previous !== previous)
            position.previous = previous;
        if (position.next !== next)
            position.next = next;
        if (position.count !== run.length)
            position.count = run.length;
        if (position.index !== i)
            position.index = i;
        if (settle && !position.settled)
            position.settled = true;
    }
}

function layout(container, settle) {
    let children;
    try {
        children = container ? container.children : null;
    } catch (error) {
        return;
    }
    if (!children)
        return;

    let run = [];
    for (let i = 0; i < children.length; ++i) {
        const child = children[i];
        if (!child.visible)
            continue;
        if (typeof child.topLeftRadius === "undefined") {
            _assign(run, settle);
            run = [];
            continue;
        }
        run.push(child);
    }
    _assign(run, settle);
}

function refresh(container) {
    if (!container || _fresh.indexOf(container) !== -1)
        return;
    _fresh.push(container);
    Qt.callLater(_clearFresh);
    layout(container, false);
    schedule(container);
}

function schedule(container) {
    if (!container)
        return;
    if (_pending.indexOf(container) === -1)
        _pending.push(container);
    Qt.callLater(_flush);
}
