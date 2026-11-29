.pragma library

function defaultPalette() {
    return [
        { paper: "#fce795", dash: "#e0ad08", ink: "#3a3008" },
        { paper: "#fbcfa6", dash: "#e2762a", ink: "#422413" },
        { paper: "#fac4d1", dash: "#dc4570", ink: "#40161f" },
        { paper: "#d9c7fa", dash: "#7c4dee", ink: "#2a1b44" },
        { paper: "#beddfa", dash: "#2280d6", ink: "#13293a" },
        { paper: "#b4e8d0", dash: "#0e9b6e", ink: "#0f2e23" },
        { paper: "#e3d3b4", dash: "#a37b3c", ink: "#372c18" },
        { paper: "#cbd6e2", dash: "#4e6579", ink: "#1a242e" },
        { paper: "#000000", dash: "#5c5c66", ink: "#f8f7f4" }
    ]
}

function component(value) {
    const hex = Math.max(0, Math.min(255, Math.round(value))).toString(16)
    return hex.length === 1 ? "0" + hex : hex
}

function hexColour(value) {
    if (typeof value !== "string") {
        return null
    }
    const source = value.trim().toLowerCase()
    if (/^#[0-9a-f]{6}$/.test(source)) {
        return source
    }
    if (/^#[0-9a-f]{8}$/.test(source)) {
        return "#" + source.slice(3)
    }
    if (/^#[0-9a-f]{3}$/.test(source)) {
        return "#" + source.charAt(1) + source.charAt(1)
            + source.charAt(2) + source.charAt(2)
            + source.charAt(3) + source.charAt(3)
    }
    return null
}

function parseColourInput(value) {
    if (typeof value !== "string") {
        return null
    }
    const trimmed = value.trim()
    const prefixed = trimmed.charAt(0) !== "#" && /^[0-9a-fA-F]{6}$/.test(trimmed)
        ? "#" + trimmed
        : trimmed
    const hex = hexColour(prefixed)
    if (hex) {
        return hex
    }
    const match = /^rgb\(\s*(\d{1,3})\s*,\s*(\d{1,3})\s*,\s*(\d{1,3})\s*\)$/i.exec(trimmed)
    if (!match) {
        return null
    }
    const channels = [Number(match[1]), Number(match[2]), Number(match[3])]
    if (channels.some(function(channel) { return channel < 0 || channel > 255 })) {
        return null
    }
    return "#" + channels.map(component).join("")
}

function hexToRgb(colour) {
    const normalized = hexColour(colour) || "#000000"
    return {
        r: parseInt(normalized.slice(1, 3), 16),
        g: parseInt(normalized.slice(3, 5), 16),
        b: parseInt(normalized.slice(5, 7), 16)
    }
}

function rgbToHex(r, g, b) {
    return "#" + component(r) + component(g) + component(b)
}

function rgbToHsv(r, g, b) {
    const rn = Math.max(0, Math.min(255, r)) / 255
    const gn = Math.max(0, Math.min(255, g)) / 255
    const bn = Math.max(0, Math.min(255, b)) / 255
    const max = Math.max(rn, gn, bn)
    const min = Math.min(rn, gn, bn)
    const delta = max - min
    let h = 0
    if (delta > 0) {
        if (max === rn) {
            h = 60 * (((gn - bn) / delta) % 6)
        } else if (max === gn) {
            h = 60 * ((bn - rn) / delta + 2)
        } else {
            h = 60 * ((rn - gn) / delta + 4)
        }
    }
    if (h < 0) {
        h += 360
    }
    const s = max === 0 ? 0 : delta / max
    return { h: h, s: s, v: max }
}

function hsvToRgb(h, s, v) {
    const hue = ((h % 360) + 360) % 360
    const sat = Math.max(0, Math.min(1, s))
    const val = Math.max(0, Math.min(1, v))
    const c = val * sat
    const x = c * (1 - Math.abs(((hue / 60) % 2) - 1))
    const m = val - c
    let rn = 0
    let gn = 0
    let bn = 0
    if (hue < 60) {
        rn = c; gn = x; bn = 0
    } else if (hue < 120) {
        rn = x; gn = c; bn = 0
    } else if (hue < 180) {
        rn = 0; gn = c; bn = x
    } else if (hue < 240) {
        rn = 0; gn = x; bn = c
    } else if (hue < 300) {
        rn = x; gn = 0; bn = c
    } else {
        rn = c; gn = 0; bn = x
    }
    return {
        r: Math.round((rn + m) * 255),
        g: Math.round((gn + m) * 255),
        b: Math.round((bn + m) * 255)
    }
}

function hexToHsv(colour) {
    const rgb = hexToRgb(colour)
    return rgbToHsv(rgb.r, rgb.g, rgb.b)
}

function hsvToHex(h, s, v) {
    const rgb = hsvToRgb(h, s, v)
    return rgbToHex(rgb.r, rgb.g, rgb.b)
}

function mix(firstHex, secondHex, ratio) {
    const t = Math.max(0, Math.min(1, ratio))
    const a = hexToRgb(firstHex)
    const b = hexToRgb(secondHex)
    return rgbToHex(
        a.r + (b.r - a.r) * t,
        a.g + (b.g - a.g) * t,
        a.b + (b.b - a.b) * t
    )
}

function darken(colour, amount) {
    const factor = Math.max(0, Math.min(1, amount))
    const rgb = hexToRgb(colour)
    return rgbToHex(rgb.r * factor, rgb.g * factor, rgb.b * factor)
}

function linearChannel(channel) {
    const normalised = Math.max(0, Math.min(255, channel)) / 255
    return normalised <= 0.04045
        ? normalised / 12.92
        : Math.pow((normalised + 0.055) / 1.055, 2.4)
}

function relativeLuminance(colour) {
    const normalized = hexColour(colour)
    if (!normalized) {
        return 0
    }
    const red = linearChannel(parseInt(normalized.slice(1, 3), 16))
    const green = linearChannel(parseInt(normalized.slice(3, 5), 16))
    const blue = linearChannel(parseInt(normalized.slice(5, 7), 16))
    return 0.2126 * red + 0.7152 * green + 0.0722 * blue
}

function contrastRatio(first, second) {
    const firstLuminance = relativeLuminance(first)
    const secondLuminance = relativeLuminance(second)
    const lighter = Math.max(firstLuminance, secondLuminance)
    const darker = Math.min(firstLuminance, secondLuminance)
    return (lighter + 0.05) / (darker + 0.05)
}

function readableInk(paper, preferredInk, fallbackInk) {
    const fallback = hexColour(fallbackInk) || inkFor(paper)
    const preferred = hexColour(preferredInk)
    return preferred && contrastRatio(preferred, paper) >= 4.5 ? preferred : fallback
}

function inkFor(paper) {
    const darkInk = "#201d1a"
    const lightInk = "#faf8f5"
    return contrastRatio(darkInk, paper) >= contrastRatio(lightInk, paper)
        ? darkInk : lightInk
}

function surfaceTokens(paper, inkOverride, dashOverride) {
    const safePaper = hexColour(paper) || "#fce795"
    const dark = relativeLuminance(safePaper) < 0.22
    const ink = hexColour(inkOverride) || inkFor(safePaper)
    const dash = hexColour(dashOverride) || (dark ? mix(safePaper, "#ffffff", 0.34) : darken(safePaper, 0.84))
    const buttonBg = dark ? mix(safePaper, "#ffffff", 0.86) : mix(safePaper, "#1c242b", 0.82)
    return {
        isDark: dark,
        paper: safePaper,
        ink: ink,
        dash: dash,
        stick: dark ? mix(safePaper, "#ffffff", 0.11) : mix(safePaper, "#000000", 0.065),
        spine: dark ? mix(safePaper, "#ffffff", 0.17) : mix(safePaper, "#000000", 0.115),
        perforation: dark ? mix(safePaper, "#ffffff", 0.34) : mix(safePaper, "#000000", 0.24),
        border: dark ? mix(safePaper, "#ffffff", 0.22) : mix(safePaper, "#000000", 0.14),
        elevated: dark ? mix(safePaper, "#ffffff", 0.10) : mix(safePaper, "#ffffff", 0.42),
        hoverFill: dark ? mix(safePaper, "#ffffff", 0.16) : mix(safePaper, "#ffffff", 0.34),
        rowTint: dark ? mix(safePaper, "#ffffff", 0.08) : mix(safePaper, "#ffffff", 0.26),
        rowHoverTint: dark ? mix(safePaper, "#ffffff", 0.15) : mix(safePaper, "#ffffff", 0.48),
        ruledLine: dark ? "#ffffff" : mix(safePaper, "#000000", 0.32),
        ruledOpacity: dark ? 0.13 : 0.18,
        buttonBg: buttonBg,
        buttonFg: inkFor(buttonBg)
    }
}

function normaliseEntry(entry) {
    const paper = entry && hexColour(entry.paper)
    if (!paper) {
        return null
    }
    const dark = relativeLuminance(paper) < 0.22
    return {
        paper: paper,
        dash: hexColour(entry.dash) || (dark ? mix(paper, "#ffffff", 0.34) : darken(paper, 0.84)),
        ink: hexColour(entry.ink) || inkFor(paper)
    }
}

function normalise(entries) {
    if (!Array.isArray(entries)) {
        return defaultPalette()
    }
    const normalized = entries.map(normaliseEntry).filter(function(entry) { return entry !== null })
    return normalized.length > 0 ? normalized : defaultPalette()
}

function fromJson(json) {
    if (typeof json !== "string" || json.trim().length === 0) {
        return defaultPalette()
    }
    try {
        return normalise(JSON.parse(json))
    } catch (error) {
        return defaultPalette()
    }
}

function toJson(entries) {
    return JSON.stringify(normalise(entries))
}

function append(entries, paper) {
    const next = normalise(entries)
    const normalizedPaper = hexColour(paper)
    if (!normalizedPaper || next.some(function(entry) { return entry.paper === normalizedPaper })) {
        return next
    }
    return next.concat([normaliseEntry({ paper: normalizedPaper })])
}

function replace(entries, index, paper) {
    const next = normalise(entries)
    const replacement = normaliseEntry({ paper: paper })
    if (!replacement || index < 0 || index >= next.length) {
        return next
    }
    if (next.some(function(entry, entryIndex) {
        return entryIndex !== index && entry.paper === replacement.paper
    })) {
        return next
    }
    return next.map(function(entry, entryIndex) {
        return entryIndex === index ? replacement : entry
    })
}

function remove(entries, index) {
    const next = normalise(entries)
    if (index <= 0 || index >= next.length) {
        return next
    }
    return next.filter(function(entry, entryIndex) { return entryIndex !== index })
}

function moveOptional(entries, fromIndex, toIndex) {
    const next = normalise(entries)
    const validFrom = typeof fromIndex === "number" && Math.floor(fromIndex) === fromIndex
    const validTo = typeof toIndex === "number" && Math.floor(toIndex) === toIndex
    if (!validFrom || !validTo || fromIndex <= 0 || toIndex <= 0
            || fromIndex >= next.length || toIndex >= next.length || fromIndex === toIndex) {
        return next
    }
    const moved = next.slice()
    const entry = moved.splice(fromIndex, 1)[0]
    moved.splice(toIndex, 0, entry)
    return moved
}

function entryKey(entry) {
    return entry.paper + "|" + entry.dash + "|" + entry.ink
}

function reorderedIndexMap(before, after) {
    const oldPalette = normalise(before)
    const newPalette = normalise(after)
    if (oldPalette.length !== newPalette.length) {
        return []
    }

    const consumed = []
    const mapping = []
    let changed = false
    for (let oldIndex = 0; oldIndex < oldPalette.length; oldIndex += 1) {
        const key = entryKey(oldPalette[oldIndex])
        let newIndex = -1
        for (let candidateIndex = 0; candidateIndex < newPalette.length; candidateIndex += 1) {
            if (consumed[candidateIndex] !== true && entryKey(newPalette[candidateIndex]) === key) {
                newIndex = candidateIndex
                consumed[candidateIndex] = true
                break
            }
        }
        if (newIndex < 0) {
            return []
        }
        mapping.push(newIndex)
        changed = changed || newIndex !== oldIndex
    }
    return changed ? mapping : []
}

function removedIndex(before, after) {
    const oldPalette = normalise(before)
    const newPalette = normalise(after)
    if (oldPalette.length !== newPalette.length + 1) {
        return -1
    }
    for (let index = 1; index < oldPalette.length; index += 1) {
        const candidate = oldPalette.filter(function(entry, entryIndex) { return entryIndex !== index })
        if (toJson(candidate) === toJson(newPalette)) {
            return index
        }
    }
    return -1
}
