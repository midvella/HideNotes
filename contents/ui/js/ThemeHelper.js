.pragma library

function appearanceMode(value) {
    if (value === "hidenotes") {
        return "hidenotes"
    }
    return value === "plasma" ? "plasma" : "adaptive"
}

function readableSystemPixelSize(pointSize) {
    const safePointSize = typeof pointSize === "number" && isFinite(pointSize) && pointSize > 0
        ? pointSize
        : 9
    return Math.max(12, Math.round(safePointSize * 96 / 72))
}

function usesPlasmaIconTheme(value) {
    return value === true
}
