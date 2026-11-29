.pragma library

function checklistOf(note) {
    return note && Array.isArray(note.checklist) ? note.checklist : []
}

function widthOf(note) {
    return note && typeof note.width === "number" && isFinite(note.width) && note.width > 0
        ? Math.round(note.width) : null
}

function heightOf(note) {
    return note && typeof note.height === "number" && isFinite(note.height) && note.height > 0
        ? Math.round(note.height) : null
}

function archivedAtOf(note) {
    return note && typeof note.archivedAt === "string" && isFinite(Date.parse(note.archivedAt))
        ? note.archivedAt : null
}

function customColorOf(note) {
    if (!note || typeof note.customColor !== "string") {
        return null
    }
    const trimmed = note.customColor.trim().toLowerCase()
    return /^#[0-9a-f]{6}$/.test(trimmed) ? trimmed : null
}

function customInkOf(note) {
    if (!note || typeof note.customInk !== "string") {
        return null
    }
    const trimmed = note.customInk.trim().toLowerCase()
    return /^#[0-9a-f]{6}$/.test(trimmed) ? trimmed : null
}

function cloneNote(note, overrides) {
    const patch = overrides || {}
    const hasCustomColor = Object.prototype.hasOwnProperty.call(patch, "customColor")
    const hasCustomInk = Object.prototype.hasOwnProperty.call(patch, "customInk")
    return {
        id: patch.id !== undefined ? patch.id : note.id,
        title: patch.title !== undefined ? patch.title : (typeof note.title === "string" ? note.title : ""),
        body: patch.body !== undefined ? patch.body : (typeof note.body === "string" ? note.body : ""),
        color: patch.color !== undefined ? patch.color : (typeof note.color === "number" ? note.color : 0),
        customColor: hasCustomColor ? patch.customColor : customColorOf(note),
        customInk: hasCustomInk ? patch.customInk : customInkOf(note),
        pinned: patch.pinned !== undefined ? patch.pinned : note.pinned === true,
        archived: patch.archived !== undefined ? patch.archived : note.archived === true,
        archivedAt: patch.archivedAt !== undefined ? patch.archivedAt : archivedAtOf(note),
        checklist: patch.checklist !== undefined ? patch.checklist : checklistOf(note),
        width: patch.width !== undefined ? patch.width : widthOf(note),
        height: patch.height !== undefined ? patch.height : heightOf(note),
        ruled: patch.ruled !== undefined ? patch.ruled : note.ruled === true
    }
}

function welcomeNote(id, title, body) {
    return {
        id: id,
        title: title,
        body: body,
        color: 0,
        customColor: null,
        customInk: null,
        pinned: false,
        archived: false,
        archivedAt: null,
        checklist: [],
        width: null,
        height: null,
        ruled: false
    }
}

function create(notes, id, paletteLength, untitledTitle) {
    const activeCount = Array.isArray(notes)
        ? notes.filter(function(n) { return n && n.archived !== true }).length
        : 0
    return {
        id: id,
        title: untitledTitle,
        body: "",
        color: activeCount % Math.max(1, paletteLength),
        customColor: null,
        customInk: null,
        pinned: false,
        archived: false,
        archivedAt: null,
        checklist: [],
        width: null,
        height: null,
        ruled: false
    }
}

function find(notes, id) {
    if (!Array.isArray(notes)) {
        return null
    }
    for (let index = 0; index < notes.length; index += 1) {
        if (notes[index] && notes[index].id === id) {
            return notes[index]
        }
    }
    return null
}

function withOrder(notes, orderedIds) {
    const byId = {}
    notes.forEach(function(note) {
        if (note && note.id) {
            byId[note.id] = note
        }
    })
    const seen = {}
    const reordered = []
    orderedIds.forEach(function(id) {
        if (byId[id] && !seen[id] && byId[id].archived !== true) {
            reordered.push(byId[id])
            seen[id] = true
        }
    })
    notes.forEach(function(note) {
        if (note && !seen[note.id]) {
            reordered.push(note)
        }
    })
    return reordered
}

function withBody(notes, id, body) {
    return notes.map(function(note) {
        return note.id === id ? cloneNote(note, { body: body }) : note
    })
}

function migrateLegacyChecklists(notes) {
    return notes.map(function(note) {
        const legacyItems = checklistOf(note)
        if (legacyItems.length === 0) {
            return note
        }
        const taskLines = legacyItems.map(function(item) {
            return "- [" + (item.done === true ? "x" : " ") + "] " + (item.text || "")
        }).join("\n")
        const body = note.body && note.body.length > 0 ? note.body + "\n\n" + taskLines : taskLines
        return cloneNote(note, { body: body, checklist: [] })
    })
}

function withToggledMarkdownChecklist(notes, id, taskIndex) {
    return notes.map(function(note) {
        if (note.id !== id) {
            return note
        }
        let seenTasks = -1
        const body = (note.body || "").split("\n").map(function(line) {
            const match = line.match(/^(\s*[-*+]\s+\[)( |x|X)(\]\s*.*)$/)
            if (!match) {
                return line
            }
            seenTasks += 1
            if (seenTasks !== taskIndex) {
                return line
            }
            return match[1] + (match[2].toLowerCase() === "x" ? " " : "x") + match[3]
        }).join("\n")
        return cloneNote(note, { body: body })
    })
}

function withColor(notes, id, color) {
    return notes.map(function(note) {
        return note.id === id
            ? cloneNote(note, { color: color, customColor: null, customInk: null })
            : note
    })
}

function withCustomColor(notes, id, customColor, customInk) {
    const normalizedHex = typeof customColor === "string" && /^#[0-9a-fA-F]{6}$/.test(customColor.trim())
        ? customColor.trim().toLowerCase()
        : null
    const normalizedInk = typeof customInk === "string" && /^#[0-9a-fA-F]{6}$/.test(customInk.trim())
        ? customInk.trim().toLowerCase()
        : null
    return notes.map(function(note) {
        return note.id === id
            ? cloneNote(note, { customColor: normalizedHex, customInk: normalizedInk })
            : note
    })
}

function withTitle(notes, id, title, fallbackTitle, allowBlank) {
    const raw = typeof title === "string" ? title : ""
    const nextTitle = allowBlank
        ? raw.slice(0, 72)
        : (raw.trim().length > 0 ? raw.trim().slice(0, 72) : fallbackTitle)
    return notes.map(function(note) {
        return note.id === id ? cloneNote(note, { title: nextTitle }) : note
    })
}

function withArchived(notes, id, archivedAt) {
    const timestamp = typeof archivedAt === "string" && isFinite(Date.parse(archivedAt)) ? archivedAt : null
    return notes.map(function(note) {
        return note.id === id ? cloneNote(note, { archived: true, archivedAt: timestamp }) : note
    })
}

function withRestored(notes, id) {
    return notes.map(function(note) {
        return note.id === id ? cloneNote(note, { archived: false, archivedAt: null }) : note
    })
}

function withoutExpiredArchived(notes, nowMs, retentionMs) {
    if (typeof nowMs !== "number" || !isFinite(nowMs)
            || typeof retentionMs !== "number" || !isFinite(retentionMs) || retentionMs <= 0) {
        return notes
    }
    return notes.filter(function(note) {
        const archivedAt = archivedAtOf(note)
        return note.archived !== true || archivedAt === null || Date.parse(archivedAt) + retentionMs > nowMs
    })
}

function withoutArchived(notes) {
    return notes.filter(function(note) { return note.archived !== true })
}

function withRuled(notes, id, ruled) {
    return notes.map(function(note) {
        return note.id === id ? cloneNote(note, { ruled: ruled === true }) : note
    })
}

function withDeletedPaletteColour(notes, removedIndex) {
    if (typeof removedIndex !== "number" || removedIndex <= 0) {
        return notes
    }
    return notes.map(function(note) {
        const current = typeof note.color === "number" ? note.color : 0
        const color = current === removedIndex ? 0 : (current > removedIndex ? current - 1 : current)
        return cloneNote(note, { color: color })
    })
}

function withRemappedPaletteColour(notes, oldToNewIndex) {
    if (!Array.isArray(oldToNewIndex) || oldToNewIndex.length === 0) {
        return notes
    }
    return notes.map(function(note) {
        const current = typeof note.color === "number" && Math.floor(note.color) === note.color
            ? note.color : 0
        const mapped = current >= 0 && current < oldToNewIndex.length
            && typeof oldToNewIndex[current] === "number"
            && Math.floor(oldToNewIndex[current]) === oldToNewIndex[current]
            && oldToNewIndex[current] >= 0
            ? oldToNewIndex[current] : 0
        return cloneNote(note, { color: mapped })
    })
}

function without(notes, id) {
    return notes.filter(function(note) { return note.id !== id })
}
