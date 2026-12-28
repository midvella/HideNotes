import QtQuick

import "js/DockLayout.js" as DockLayout
import "js/NoteStore.js" as NoteStore
import "js/Translations.js" as Translations
import "js/PaletteHelper.js" as PaletteHelper
import "js/ThemeHelper.js" as ThemeHelper

Item {
    id: root

    required property var configuration
    required property font systemDefaultFont
    required property color systemTextColour
    required property color systemBackgroundColour
    required property color systemHighlightColour
    required property color systemHighlightedTextColour

    property bool panelVisible: false
    property bool autoHideFan: true
    property bool seedEmptyStorage: true
    property string systemAppearanceLabel: "Plasma"
    property string storageError: ""

    signal panelActivationRequested()

    readonly property var palette: PaletteHelper.fromJson(root.configuration.paletteJson)
    property var appliedPalette: []
    property bool paletteReady: false

    property var notes: []
    property string selectedId: ""
    readonly property var selectedNote: selectedId === "" ? null : NoteStore.find(notes, selectedId)

    readonly property string languageSetting: root.configuration.language || ""
    readonly property string language: Translations.effectiveLanguage(languageSetting, Qt.locale().uiLanguages)
    readonly property string fanDirection: DockLayout.fanDirection(root.configuration.fanDirection)
    readonly property string stickEdge: DockLayout.stickEdge(root.configuration.stickEdge, fanDirection)
    readonly property bool horizontalSticks: DockLayout.horizontalSticks(stickEdge)
    readonly property bool showStickTitles: root.configuration.showStickTitles !== false
    readonly property string idleDisplayMode: DockLayout.idleDisplayMode(root.configuration.idleDisplayMode)
    readonly property bool showTrafficLight: idleDisplayMode === "trafficLight"
    readonly property bool keepSticksVisible: DockLayout.keepsFanVisible(idleDisplayMode)
    readonly property bool formattedEditing: root.configuration.formattedEditing === true

    readonly property string appearanceMode: ThemeHelper.appearanceMode(root.configuration.appearanceMode)
    readonly property bool usesPlasmaAppearance: appearanceMode === "plasma"
    readonly property bool usePlasmaIconTheme: ThemeHelper.usesPlasmaIconTheme(root.configuration.usePlasmaIconTheme)

    readonly property int systemDefaultNoteFontSize: ThemeHelper.readableSystemPixelSize(systemDefaultFont.pointSize)
    readonly property string systemDefaultNoteFontFamily: systemDefaultFont.family || "Noto Sans"

    readonly property int noteFontSize: ThemeHelper.notePixelSize(
        root.configuration.noteFontSize, systemDefaultNoteFontSize
    )
    readonly property string noteFontFamily: configuredFontFamily(
        root.configuration.noteFontFamily, root.configuration.useSystemNoteFont !== false
    )
    readonly property string archiveRetention: configuredArchiveRetention(root.configuration.archiveRetention)

    readonly property int minimumNoteWidth: 420
    readonly property int minimumNoteHeight: 300
    readonly property int iconSizeXs: 16
    readonly property int addIconSize: 22
    readonly property int cardActionIconSize: iconSizeXs

    readonly property color actionIconColour: selectedNote
        ? noteColour(selectedNote).ink
        : (usesPlasmaAppearance ? colour(0).ink : "#667784")
    readonly property color actionIconBorder: usesPlasmaAppearance
        ? Qt.rgba(actionIconColour.r, actionIconColour.g, actionIconColour.b, 0.24)
        : "#d3dce3"
    readonly property color actionIconOnDarkColour: usesPlasmaAppearance ? systemHighlightedTextColour : "#c8d1d8"

    readonly property int fixedNoteWidth: DockLayout.fixedNoteDimension(
        root.configuration.fixedNoteWidth, minimumNoteWidth, 640
    )
    readonly property int fixedNoteHeight: DockLayout.fixedNoteDimension(
        root.configuration.fixedNoteHeight, minimumNoteHeight, 480
    )
    readonly property int selectedNoteWidth: fixedNoteWidth
    readonly property int selectedNoteHeight: fixedNoteHeight
    readonly property bool opensRightToLeft: stickEdge === "right"

    property string hoveredId: ""
    property string draggingNoteId: ""
    property bool dragActive: false
    property bool suppressStickClick: false
    property real dragPointerAxis: 0
    property var dragPreviewOrder: []
    property real dragStartAxis: 0

    property bool archiveDrawerOpen: false
    property string undoArchiveId: ""
    property bool archiveUndoVisible: false
    property bool compactPointerInside: false
    property bool fanPointerInside: false
    readonly property bool savingPending: saveDebounceTimer.running

    readonly property var activeNotes: notes.filter(function(note) { return note && note.archived !== true })
    readonly property var archivedNotes: notes.filter(function(note) { return note && note.archived === true }).slice().sort(function(first, second) {
        return String(second.archivedAt || "").localeCompare(String(first.archivedAt || ""))
    })
    readonly property var visibleNotes: activeNotes
    readonly property var cardNavigationNotes: visibleNotes

    signal flushPendingEditsRequested()

    function text(english, russian) {
        return Translations.text(language, english, russian)
    }

    function displayTitle(note) {
        const raw = note && typeof note.title === "string" ? note.title.trim() : ""
        return raw.length > 0 ? raw : text("Untitled note", "Новая заметка")
    }

    function configuredFontFamily(value, useSystemFont) {
        if (useSystemFont) {
            return systemDefaultNoteFontFamily
        }
        return typeof value === "string" && value.trim().length > 0 ? value.trim() : systemDefaultNoteFontFamily
    }

    function configuredArchiveRetention(value) {
        return value === "30m" || value === "1d" || value === "7d" || value === "30d" ? value : "never"
    }

    function archiveRetentionMilliseconds(retention) {
        if (retention === "30m") return 30 * 60 * 1000
        if (retention === "1d") return 24 * 60 * 60 * 1000
        if (retention === "7d") return 7 * 24 * 60 * 60 * 1000
        if (retention === "30d") return 30 * 24 * 60 * 60 * 1000
        return 0
    }

    function archiveDateLabel(value) {
        return typeof value === "string" && isFinite(Date.parse(value))
            ? new Date(value).toLocaleString(Qt.locale(language), Locale.ShortFormat)
            : text("Date unavailable", "Дата недоступна")
    }

    function colour(index) {
        const safeIndex = typeof index === "number" && isFinite(index) ? Math.floor(index) : 0
        const entry = palette[((safeIndex % palette.length) + palette.length) % palette.length]
        if (usesPlasmaAppearance) {
            return {
                paper: entry.paper,
                ink: PaletteHelper.readableInk(entry.paper, systemTextColour.toString(), entry.ink),
                dash: entry.dash
            }
        }
        return entry
    }

    function noteColour(note) {
        if (note && typeof note.customColor === "string" && PaletteHelper.hexColour(note.customColor)) {
            const paperHex = PaletteHelper.hexColour(note.customColor)
            const inkHex = (typeof note.customInk === "string" && PaletteHelper.hexColour(note.customInk))
                ? PaletteHelper.hexColour(note.customInk)
                : (usesPlasmaAppearance
                    ? PaletteHelper.readableInk(paperHex, systemTextColour.toString(), PaletteHelper.inkFor(paperHex))
                    : PaletteHelper.inkFor(paperHex))
            const tokens = PaletteHelper.surfaceTokens(paperHex, inkHex, null)
            return { paper: tokens.paper, ink: tokens.ink, dash: tokens.dash }
        }
        return colour(note ? note.color : 0)
    }

    function surfaceTokensForColour(entry) {
        if (!entry) {
            return PaletteHelper.surfaceTokens("#fce795", "#3a3008", "#e0ad08")
        }
        return PaletteHelper.surfaceTokens(entry.paper, entry.ink, entry.dash)
    }

    function dragVisualIndex(id, fallbackIndex) {
        if (!dragActive || dragPreviewOrder.length === 0) {
            return fallbackIndex
        }
        const previewIndex = dragPreviewOrder.indexOf(id)
        return previewIndex >= 0 ? previewIndex : fallbackIndex
    }

    function dragOrderForTarget(targetIndex) {
        const ids = visibleNotes.map(function(note) { return note.id })
        const sourceIndex = ids.indexOf(draggingNoteId)
        if (sourceIndex < 0) {
            return ids
        }
        ids.splice(sourceIndex, 1)
        ids.splice(Math.max(0, Math.min(ids.length, targetIndex)), 0, draggingNoteId)
        return ids
    }

    function beginStickDrag(id, pointX, pointY) {
        draggingNoteId = id
        dragActive = false
        suppressStickClick = false
        dragPreviewOrder = visibleNotes.map(function(note) { return note.id })
        dragStartAxis = horizontalSticks ? pointX : pointY
        dragPointerAxis = dragStartAxis
    }

    function updateStickDrag(pointX, pointY, axisLength, tabLength, inset, pitch) {
        if (draggingNoteId === "") {
            return
        }
        const axis = horizontalSticks ? pointX : pointY
        if (!dragActive && Math.abs(axis - dragStartAxis) < 6) {
            return
        }
        dragActive = true
        dragPointerAxis = axis
        const targetIndex = DockLayout.dragTargetIndex(
            axis, axisLength, tabLength, visibleNotes.length, inset, pitch, stickEdge
        )
        const nextOrder = dragOrderForTarget(targetIndex)
        if (JSON.stringify(nextOrder) !== JSON.stringify(dragPreviewOrder)) {
            dragPreviewOrder = nextOrder
        }
    }

    function endStickDrag() {
        if (draggingNoteId === "") {
            return
        }
        if (dragActive) {
            notes = NoteStore.withOrder(notes, dragPreviewOrder)
            saveNotes()
            suppressStickClick = true
        }
        draggingNoteId = ""
        dragActive = false
        dragPreviewOrder = []
    }

    function cancelStickDrag() {
        draggingNoteId = ""
        dragActive = false
        dragPreviewOrder = []
    }

    function consumeSuppressedStickClick() {
        if (!suppressStickClick) {
            return false
        }
        suppressStickClick = false
        return true
    }

    function draggedStickX(id, fallback, width) {
        return dragActive && id === draggingNoteId && horizontalSticks ? dragPointerAxis - width / 2 : fallback
    }

    function draggedStickY(id, fallback, height) {
        return dragActive && id === draggingNoteId && !horizontalSticks ? dragPointerAxis - height / 2 : fallback
    }

    function reconcilePaletteChange() {
        if (!paletteReady) {
            return
        }
        const removedIndex = PaletteHelper.removedIndex(appliedPalette, palette)
        const oldToNewIndex = PaletteHelper.reorderedIndexMap(appliedPalette, palette)
        if (removedIndex > 0) {
            notes = NoteStore.withDeletedPaletteColour(notes, removedIndex)
            saveNotes()
        } else if (oldToNewIndex.length > 0) {
            notes = NoteStore.withRemappedPaletteColour(notes, oldToNewIndex)
            saveNotes()
        }
        appliedPalette = palette
    }

    function loadNotes() {
        try {
            const parsed = JSON.parse(root.configuration.notesJson || "[]")
            const loadedNotes = Array.isArray(parsed)
                ? parsed.filter(function(note) { return note && typeof note === "object" && note.id !== undefined })
                : []
            notes = NoteStore.migrateLegacyChecklists(loadedNotes)
            if (JSON.stringify(notes) !== JSON.stringify(loadedNotes)) {
                saveNotes()
            }
        } catch (error) {
            console.warn("Hide Notes: ignoring malformed stored notes", error)
            notes = []
        }
        if (notes.length === 0 && (seedEmptyStorage || !root.configuration.notesJson)) {
            notes = [NoteStore.welcomeNote(
                Date.now().toString(),
                text("Welcome to Hide Notes", "Добро пожаловать в Hide Notes"),
                text("Hover the edge tab to open your notes.", "Наведите курсор на плашку у края экрана.")
            )]
            saveNotes()
        }
    }

    function saveNotes() {
        saveDebounceTimer.stop()
        const serialized = JSON.stringify(notes)
        if (root.configuration.notesJson !== serialized) {
            root.configuration.notesJson = serialized
            root.configuration.writeConfig()
        } else if (storageError !== "") {
            root.configuration.writeConfig()
        }
    }

    function updateConfiguration(key, value) {
        const config = root.configuration
        if (config[key] !== value) {
            config[key] = value
            config.writeConfig()
        }
    }

    function scheduleSaveNotes() {
        saveDebounceTimer.restart()
    }

    function flushPendingEdits() {
        flushPendingEditsRequested()
        if (saveDebounceTimer.running || storageError !== "") {
            saveNotes()
        }
    }

    function purgeExpiredArchives() {
        const retentionMs = archiveRetentionMilliseconds(archiveRetention)
        const next = NoteStore.withoutExpiredArchived(notes, Date.now(), retentionMs)
        if (next.length === notes.length) {
            return
        }
        notes = next
        if (undoArchiveId !== "" && !NoteStore.find(notes, undoArchiveId)) {
            undoArchiveId = ""
            archiveUndoVisible = false
        }
        saveNotes()
    }

    function noteById(id) {
        return NoteStore.find(notes, id)
    }

    function createNote() {
        flushPendingEdits()
        const note = NoteStore.create(
            notes,
            Date.now().toString(),
            palette.length,
            ""
        )
        notes = [note].concat(notes)
        saveNotes()
        archiveDrawerOpen = false
        selectedId = note.id
        showNotes()
        return note.id
    }

    function updateBody(id, body) {
        const existing = NoteStore.find(notes, id)
        if (!existing || existing.archived === true || existing.body === body) {
            return
        }
        notes = NoteStore.withBody(notes, id, body)
        scheduleSaveNotes()
    }

    function updateTitle(id, title, isLiveDraft) {
        const existing = noteById(id)
        if (!existing || existing.archived === true) {
            return
        }
        const draft = isLiveDraft === true
        const next = NoteStore.withTitle(notes, id, title, "", draft)
        if (NoteStore.find(next, id).title !== existing.title) {
            notes = next
            if (draft) {
                scheduleSaveNotes()
            }
        }
        if (!draft) {
            saveNotes()
        }
    }

    function toggleMarkdownChecklist(id, taskIndex) {
        const next = NoteStore.withToggledMarkdownChecklist(notes, id, taskIndex)
        const changed = NoteStore.find(next, id)
        if (!changed) {
            return
        }
        notes = next
        saveNotes()
    }

    function setColor(id, color) {
        const next = NoteStore.withColor(notes, id, color)
        notes = next
        scheduleSaveNotes()
    }

    function setCustomColor(id, customHex, customInk) {
        const next = NoteStore.withCustomColor(notes, id, customHex, customInk)
        const changed = NoteStore.find(next, id)
        if (!changed) {
            return
        }
        notes = next
        scheduleSaveNotes()
    }

    function addCustomColorToPalette(noteId, hex) {
        const normalized = PaletteHelper.hexColour(hex)
        if (!normalized) {
            return
        }
        const nextPalette = PaletteHelper.append(palette, normalized)
        const json = PaletteHelper.toJson(nextPalette)
        updateConfiguration("paletteJson", json)
        let targetIndex = -1
        for (let i = 0; i < nextPalette.length; i += 1) {
            if (nextPalette[i].paper === normalized) {
                targetIndex = i
                break
            }
        }
        if (targetIndex >= 0 && noteId) {
            setColor(noteId, targetIndex)
        }
    }

    function setRuled(id, ruled) {
        const next = NoteStore.withRuled(notes, id, ruled)
        const changed = NoteStore.find(next, id)
        if (!changed) {
            return
        }
        notes = next
        saveNotes()
    }

    function deleteNote(id) {
        notes = NoteStore.without(notes, id)
        if (selectedId === id) {
            selectedId = ""
        }
        if (undoArchiveId === id) {
            undoArchiveId = ""
            archiveUndoVisible = false
            archiveUndoTimer.stop()
        }
        saveNotes()
    }

    function clearArchivedNotes() {
        if (archivedNotes.length === 0) {
            return
        }
        notes = NoteStore.withoutArchived(notes)
        undoArchiveId = ""
        archiveUndoVisible = false
        archiveUndoTimer.stop()
        saveNotes()
    }

    function restoreArchivedNote(id) {
        const archived = noteById(id)
        if (!archived || archived.archived !== true) {
            return
        }
        flushPendingEdits()
        notes = NoteStore.withRestored(notes, id)
        if (undoArchiveId === id) {
            undoArchiveId = ""
            archiveUndoVisible = false
            archiveUndoTimer.stop()
        }
        saveNotes()
        selectedId = id
        archiveDrawerOpen = false
        showNotes()
    }

    function openArchive() {
        flushPendingEdits()
        selectedId = ""
        archiveDrawerOpen = true
        showNotes()
    }

    function closeArchive() {
        archiveDrawerOpen = false
        if (idleDisplayMode === "hidden" && selectedId === "" && !compactPointerInside && !fanPointerInside) {
            scheduleHiddenFanClose()
        }
    }

    function archiveNote(id) {
        flushPendingEdits()
        if (!NoteStore.find(notes, id)) {
            return
        }
        notes = NoteStore.withArchived(notes, id, new Date().toISOString())
        selectedId = ""
        archiveDrawerOpen = false
        saveNotes()
        undoArchiveId = id
        archiveUndoVisible = true
        archiveUndoTimer.restart()
        showNotes(false)
    }

    function undoArchive() {
        if (undoArchiveId !== "") {
            restoreArchivedNote(undoArchiveId)
        }
    }

    function scheduleHiddenFanClose() {
        if (autoHideFan && idleDisplayMode === "hidden" && selectedId === "" && !archiveDrawerOpen && !archiveUndoVisible) {
            hiddenFanCloseTimer.restart()
        }
    }

    function showNotes(activateWindow) {
        hiddenFanCloseTimer.stop()
        panelVisible = true
        if (activateWindow !== false) {
            panelActivationRequested()
        }
    }

    function closeNoteCard() {
        flushPendingEdits()
        selectedId = ""
        if (keepSticksVisible || archiveDrawerOpen) {
            showNotes(false)
        } else {
            panelVisible = false
        }
    }

    function applyIdleDisplayMode() {
        if (selectedId !== "" || archiveDrawerOpen) {
            return
        }
        if (DockLayout.keepsFanVisible(idleDisplayMode)) {
            Qt.callLater(function() {
                if (root.keepSticksVisible && root.selectedId === "" && !root.archiveDrawerOpen) {
                    root.showNotes(false)
                }
            })
        } else if (panelVisible) {
            panelVisible = false
        }
    }

    function openNote(id) {
        if (id === selectedId) {
            archiveDrawerOpen = false
            showNotes()
            return
        }
        flushPendingEdits()
        const note = noteById(id)
        if (!note || note.archived === true) {
            return
        }
        selectedId = id
        archiveDrawerOpen = false
        showNotes()
    }

    Component.onCompleted: {
        loadNotes()
        purgeExpiredArchives()
        appliedPalette = palette
        paletteReady = true
        applyIdleDisplayMode()
    }
    Component.onDestruction: flushPendingEdits()

    onIdleDisplayModeChanged: applyIdleDisplayMode()
    onPaletteChanged: reconcilePaletteChange()
    onArchiveRetentionChanged: purgeExpiredArchives()
    onPanelVisibleChanged: {
        if (!panelVisible) {
            flushPendingEdits()
            selectedId = ""
            archiveDrawerOpen = false
            fanPointerInside = false
        }
    }

    onFanPointerInsideChanged: {
        if (fanPointerInside) {
            hiddenFanCloseTimer.stop()
        } else {
            scheduleHiddenFanClose()
        }
    }

    onCompactPointerInsideChanged: {
        if (compactPointerInside) {
            hiddenFanCloseTimer.stop()
        } else {
            scheduleHiddenFanClose()
        }
    }

    Timer {
        id: saveDebounceTimer
        interval: 180
        repeat: false
        onTriggered: root.saveNotes()
    }

    Timer {
        id: archiveUndoTimer
        interval: 8000
        repeat: false
        onTriggered: {
            root.archiveUndoVisible = false
            root.undoArchiveId = ""
            root.scheduleHiddenFanClose()
        }
    }

    Timer {
        interval: 60000
        repeat: true
        running: true
        onTriggered: root.purgeExpiredArchives()
    }

    Timer {
        id: hiddenFanCloseTimer
        interval: 180
        repeat: false
        onTriggered: {
            if (root.idleDisplayMode === "hidden"
                    && root.selectedId === ""
                    && !root.archiveDrawerOpen
                    && !root.archiveUndoVisible
                    && !root.compactPointerInside
                    && !root.fanPointerInside) {
                root.panelVisible = false
            }
        }
    }
}
