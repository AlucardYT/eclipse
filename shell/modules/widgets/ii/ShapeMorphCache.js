.pragma library

.import "shapes/shapes/morph.js" as Morph

var _entries = new Map();
var _nextId = 1;
var _limit = 128;

function _id(polygon) {
    if (polygon.__morphCacheId === undefined)
        polygon.__morphCacheId = _nextId++;
    return polygon.__morphCacheId;
}

function entry(start, end) {
    if (!start || !end)
        return null;
    const key = _id(start) + ":" + _id(end);
    let found = _entries.get(key);
    if (!found) {
        if (_entries.size >= _limit)
            _entries.clear();
        found = {
            morph: new Morph.Morph(start, end),
            settled: null
        };
        _entries.set(key, found);
    }
    return found;
}

function settledCubics(found) {
    if (!found)
        return [];
    if (found.settled === null)
        found.settled = found.morph.asCubics(1);
    return found.settled;
}
