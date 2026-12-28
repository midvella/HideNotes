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

function notePixelSize(value, systemSize) {
    return typeof value === "number" && isFinite(value) && value > 0
        ? Math.max(10, Math.min(24, Math.round(value)))
        : systemSize
}

function usesPlasmaIconTheme(value) {
    return value === true
}
