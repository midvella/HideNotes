.pragma library

function isBlockSeparator(character) {
    return character === "\u2028" || character === "\u2029" || character === "\n"
}

function visualBlockRange(plainText, selectionStart, selectionEnd) {
    const text = plainText || ""
    let start = Math.max(0, Math.min(text.length, selectionStart))
    let end = Math.max(start, Math.min(text.length, selectionEnd))
    while (start > 0 && !isBlockSeparator(text.charAt(start - 1))) {
        start -= 1
    }
    while (end < text.length && !isBlockSeparator(text.charAt(end))) {
        end += 1
    }
    return { start: start, end: end }
}

function withBlockMarker(markdown, marker) {
    const source = (markdown || "").replace(/\r\n/g, "\n").replace(/\n+$/, "")
    return source.split("\n").map(function(line) {
        return line.trim().length === 0 ? line : marker + line
    }).join("\n")
}

function toggleBlockMarker(markdown, marker) {
    const source = (markdown || "").replace(/\r\n/g, "\n").replace(/\n+$/, "")
    const lines = source.split("\n")
    const isTaskMarker = marker.indexOf("[") >= 0
    const stripRegex = isTaskMarker ? /^\s*[-*+]\s+\[[ xX]\]\s*/ : /^\s*>\s?/
    const hasMarker = function(line) {
        return stripRegex.test(line)
    }
    const nonEmpty = lines.filter(function(line) { return line.trim().length > 0 })
    if (nonEmpty.length === 0) {
        return ""
    }
    const allMarked = nonEmpty.every(hasMarker)
    return lines.map(function(line) {
        if (line.trim().length === 0) {
            return line
        }
        return allMarked ? line.replace(stripRegex, "") : (hasMarker(line) ? line : marker + line)
    }).join("\n")
}

function visibleInlineText(markdown) {
    return (markdown || "")
        .replace(/!\[([^\]]*)\]\([^)]*\)/g, "$1")
        .replace(/\[([^\]]+)\]\([^)]*\)/g, "$1")
        .replace(/[*_~`]/g, "")
        .replace(/\\([\\`*_{}\[\]()#+\-.!>])/g, "$1")
}

function findBlockPosition(rendered, label, searchFrom) {
    if (label.length === 0) {
        let pos = searchFrom
        while (pos < rendered.length && isBlockSeparator(rendered.charAt(pos))) {
            pos += 1
        }
        return pos
    }
    let cursor = searchFrom
    while (cursor <= rendered.length - label.length) {
        const hit = rendered.indexOf(label, cursor)
        if (hit < 0) {
            return -1
        }
        if (hit === 0 || isBlockSeparator(rendered.charAt(hit - 1))) {
            return hit
        }
        cursor = hit + 1
    }
    return rendered.indexOf(label, searchFrom)
}

function checklistEntries(markdown, plainText) {
    return extractDecorations(markdown, plainText).checklists
}

function quoteEntries(markdown, plainText) {
    return extractDecorations(markdown, plainText).quotes
}

function extractDecorations(markdown, plainText) {
    const rendered = plainText || ""
    const checklists = []
    const quotes = []
    let checklistFrom = 0
    let quoteFrom = 0
    let taskIndex = 0
    const lines = (markdown || "").replace(/\r\n/g, "\n").split("\n")

    for (let i = 0; i < lines.length; i += 1) {
        const line = lines[i]
        const taskMatch = line.match(/^\s*[-*+]\s+\[([ xX])\]\s*(.*)$/)
        if (taskMatch) {
            const label = visibleInlineText(taskMatch[2])
            const position = findBlockPosition(rendered, label, checklistFrom)
            if (position >= 0) {
                checklists.push({
                    taskIndex: taskIndex,
                    checked: taskMatch[1].toLowerCase() === "x",
                    label: label,
                    position: position
                })
                checklistFrom = position + Math.max(1, label.length)
            }
            taskIndex += 1
            continue
        }

        const quoteMatch = line.match(/^\s*>\s?(.*)$/)
        if (quoteMatch) {
            const qLabel = visibleInlineText(quoteMatch[1])
            const qPosition = qLabel.length > 0 ? findBlockPosition(rendered, qLabel, quoteFrom) : -1
            if (qPosition >= 0) {
                quotes.push({ label: qLabel, position: qPosition })
                quoteFrom = qPosition + Math.max(1, qLabel.length)
            }
        }
    }

    return { checklists: checklists, quotes: quotes }
}
