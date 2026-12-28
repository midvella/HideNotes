.pragma library

function forGlyph(glyph) {
    const names = {
        "magnifying-glass": "edit-find",
        "caret-up": "go-up",
        "caret-down": "go-down",
        "text-strikethrough": "format-text-strikethrough",
        "plus": "list-add",
        "plus-circle": "list-add",
        "archive": "archive",
        "folder-open": "folder-open",
        "arrow-counter-clockwise": "edit-undo",
        "trash-simple": "edit-delete",
        "check-square": "task-complete",
        "text-b": "format-text-bold",
        "text-italic": "format-text-italic",
        "text-aa": "format-text-symbol",
        "palette": "color-picker",
        "quotes": "format-text-blockquote",
        "list": "view-list-text",
        "x": "window-close"
    }
    return names[glyph] || ""
}
