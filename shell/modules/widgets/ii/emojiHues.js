.pragma library

function hueForCategory(category) {
    switch (String(category ?? "")) {
    case "people": return 28;
    case "nature": return 104;
    case "food": return 12;
    case "objects": return 212;
    case "symbols": return 286;
    default: return 0;
    }
}
