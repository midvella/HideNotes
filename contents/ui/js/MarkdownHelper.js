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
    if (end > start && isBlockSeparator(text.charAt(end - 1))) {
        end -= 1
    }
    while (end < text.length && !isBlockSeparator(text.charAt(end))) {
        end += 1
    }
    return { start: start, end: end }
}

function inlineMarkerEdit(source, start, end, marker) {
    const selected = source.slice(start, end)
    const content = selected.trim()
    if (!content) {
        return { start: start, end: end, text: selected, selectionStart: start, selectionEnd: end }
    }
    const offset = selected.indexOf(content)
    const contentStart = start + offset
    const contentEnd = contentStart + content.length
    const outerStart = contentStart - marker.length
    const outerEnd = contentEnd + marker.length
    const exactDelimiter = marker !== "*" || (source[outerStart - 1] !== "*" && source[outerEnd] !== "*")
    if (exactDelimiter && outerStart >= 0 && source.slice(outerStart, contentStart) === marker
            && source.slice(contentEnd, outerEnd) === marker) {
        return {
            start: outerStart, end: outerEnd, text: content,
            selectionStart: outerStart, selectionEnd: outerStart + content.length
        }
    }
    const enclosed = content.length > marker.length * 2 && content.startsWith(marker) && content.endsWith(marker)
    const exactInside = marker !== "*" || (content[1] !== "*" && content[content.length - 2] !== "*")
    const replacement = enclosed && exactInside ? content.slice(marker.length, -marker.length) : marker + content + marker
    const selectionStart = enclosed && exactInside ? contentStart : contentStart + marker.length
    return {
        start: contentStart, end: contentEnd, text: replacement,
        selectionStart: selectionStart,
        selectionEnd: selectionStart + (enclosed && exactInside ? replacement.length : content.length)
    }
}

function escapeAutomaticLinks(text) {
    return text.replace(/\b(https?|ftp):(?=\/\/)|\b(www)\.(?=[a-z0-9])|([a-z0-9._%+-]+)@(?=[a-z0-9.-]+\.[a-z]{2,})/gi,
        function(match, scheme, webPrefix, mailbox) {
            if (scheme) return scheme + "&#58;"
            if (webPrefix) return webPrefix + "&#46;"
            return mailbox + "&#64;"
        })
}

function withoutAutomaticLinks(line) {
    const authoredMarkup = /(^ {0,3}\[[^\]\r\n]+\]:[ \t]*(?:<[^<>\r\n]+>|\S+)|\[[^\]\r\n]+\]\([ \t]*(?:<[^<>\r\n]+>|(?:[^\s()<>\\]|\\.|(?:\([^()\r\n]*\)))+)|<(?:https?:\/\/|mailto:)[^\s<>]+>)|(\x60+)[^\x60]*\2(?!\x60)/gi
    let result = ""
    let from = 0
    let piece
    while ((piece = authoredMarkup.exec(line)) !== null) {
        let cursor = piece.index
        while (cursor > 0 && line[cursor - 1] === "\\") cursor -= 1
        if ((piece.index - cursor) % 2 === 1) continue
        result += escapeAutomaticLinks(line.slice(from, piece.index)) + piece[0]
        from = authoredMarkup.lastIndex
    }
    return result + escapeAutomaticLinks(line.slice(from))
}

function previewMarkdown(source) {
    // The preview uses Qt's Markdown renderer. Escape HTML and images so notes
    // never load resources, and suppress implicit links from its GFM dialect.
    const safe = source.replace(/(<(?:https?:\/\/|mailto:)[^\s<>]+>)|<(?=\/?[A-Za-z]|[!?])|!\[/gi, function(match, explicit) {
        return explicit || (match === "![" ? "!\\[" : "&lt;")
    })
    let fence = ""
    return safe.split("\n").map(function(line) {
        const marker = line.match(/^ {0,3}(\x60{3,}|~{3,})(.*)$/)
        if (fence) {
            if (marker && marker[1][0] === fence[0] && marker[1].length >= fence.length && marker[2].trim() === "") fence = ""
            return line
        }
        if (marker) {
            fence = marker[1]
            return line
        }
        return withoutAutomaticLinks(line)
    }).join("\n")
}

function toggleBlockMarker(markdown, marker) {
    const source = markdown || ""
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
