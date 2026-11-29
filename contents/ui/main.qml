import QtQuick
import QtQuick.Controls

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

import "js/DockLayout.js" as DockLayout
import "js/NoteStore.js" as NoteStore
import "js/Translations.js" as Translations
import "js/PaletteHelper.js" as PaletteHelper
import "js/ThemeHelper.js" as ThemeHelper

PlasmoidItem {
    id: root

    width: 12
    height: 68

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: root.text("Open archive") + " (" + root.archivedNotes.length + ")"
            icon.name: "folder-open"
            onTriggered: root.openArchive()
        }
    ]
    Plasmoid.icon: "note"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.userBackgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    hideOnWindowDeactivate: DockLayout.hidesDialogOnDeactivate(idleDisplayMode)
    toolTipMainText: "Hide Notes"
    toolTipSubText: activeNotes.length + " " + text("notes", "заметок")

    readonly property var palette: PaletteHelper.fromJson(Plasmoid.configuration.paletteJson)
    property var appliedPalette: []
    property bool paletteReady: false

    property var notes: []
    property string selectedId: ""
    property var selectedNote: null
    property var dialogAnchor: null
    property bool _aligningDialog: false

    readonly property string language: Translations.normalize(
        (Plasmoid.configuration.language && Plasmoid.configuration.language.length > 0)
            ? Plasmoid.configuration.language
            : Qt.locale().name
    )
    readonly property string fanDirection: DockLayout.fanDirection(Plasmoid.configuration.fanDirection)
    readonly property string stickEdge: DockLayout.stickEdge(Plasmoid.configuration.stickEdge, fanDirection)
    readonly property bool horizontalSticks: DockLayout.horizontalSticks(stickEdge)
    readonly property bool showStickTitles: Plasmoid.configuration.showStickTitles !== false
    readonly property string idleDisplayMode: DockLayout.idleDisplayMode(Plasmoid.configuration.idleDisplayMode)
    readonly property bool showTrafficLight: idleDisplayMode === "trafficLight"
    readonly property bool keepSticksVisible: DockLayout.keepsFanVisible(idleDisplayMode)
    readonly property bool formattedEditing: Plasmoid.configuration.formattedEditing === true

    readonly property string appearanceMode: ThemeHelper.appearanceMode(Plasmoid.configuration.appearanceMode)
    readonly property bool usesPlasmaAppearance: appearanceMode === "plasma"
    readonly property bool usePlasmaIconTheme: ThemeHelper.usesPlasmaIconTheme(Plasmoid.configuration.usePlasmaIconTheme)

    readonly property font systemDefaultFont: Kirigami.Theme.defaultFont
    readonly property int systemDefaultNoteFontSize: ThemeHelper.readableSystemPixelSize(systemDefaultFont.pointSize)
    readonly property string systemDefaultNoteFontFamily: systemDefaultFont.family || "Noto Sans"

    readonly property color systemTextColour: Kirigami.Theme.textColor
    readonly property color systemBackgroundColour: Kirigami.Theme.backgroundColor
    readonly property color systemHighlightColour: Kirigami.Theme.highlightColor
    readonly property color systemHighlightedTextColour: Kirigami.Theme.highlightedTextColor

    readonly property int noteFontSize: configuredFontSize(
        Plasmoid.configuration.noteFontSize, Plasmoid.configuration.useSystemNoteFont !== false
    )
    readonly property string noteFontFamily: configuredFontFamily(
        Plasmoid.configuration.noteFontFamily, Plasmoid.configuration.useSystemNoteFont !== false
    )
    readonly property string archiveRetention: configuredArchiveRetention(Plasmoid.configuration.archiveRetention)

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
        Plasmoid.configuration.fixedNoteWidth, minimumNoteWidth, 640
    )
    readonly property int fixedNoteHeight: DockLayout.fixedNoteDimension(
        Plasmoid.configuration.fixedNoteHeight, minimumNoteHeight, 480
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

    function configuredFontSize(value, useSystemFont) {
        if (useSystemFont) {
            return systemDefaultNoteFontSize
        }
        const candidate = typeof value === "number" && isFinite(value) ? Math.round(value) : 12
        return Math.max(10, Math.min(24, candidate))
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
            ? Qt.formatDateTime(new Date(value), (language === "ru" || language === "tr") ? "dd.MM.yyyy HH:mm" : "MMM d, yyyy HH:mm")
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
            selectedNote = selectedId === "" ? null : NoteStore.find(notes, selectedId)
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

    function alignDialogToScreenEdge() {
        if (!noteDialog.visible || _aligningDialog) {
            return
        }
        const screen = root.screenGeometry
        const usableScreen = root.availableScreenRect
        if (screen.width <= 0 || screen.height <= 0 || usableScreen.width <= 0 || usableScreen.height <= 0) {
            return
        }
        _aligningDialog = true
        const anchor = (root.dialogAnchor || root).mapToGlobal(0, 0)
        const position = DockLayout.dialogScreenPosition(
            screen, usableScreen, anchor, noteDialog.width, noteDialog.height, root.stickEdge
        )
        if (Math.abs(noteDialog.x - position.x) >= 1) {
            noteDialog.x = position.x
        }
        if (Math.abs(noteDialog.y - position.y) >= 1) {
            noteDialog.y = position.y
        }
        _aligningDialog = false
    }

    function scheduleDialogEdgeAlignment() {
        if (noteDialog.visible && !_aligningDialog) {
            dialogEdgeAlignmentTimer.restart()
        }
    }

    function reconcilePaletteChange() {
        if (!paletteReady) {
            return
        }
        const removedIndex = PaletteHelper.removedIndex(appliedPalette, palette)
        const oldToNewIndex = PaletteHelper.reorderedIndexMap(appliedPalette, palette)
        if (removedIndex > 0) {
            notes = NoteStore.withDeletedPaletteColour(notes, removedIndex)
            selectedNote = selectedId === "" ? null : NoteStore.find(notes, selectedId)
            saveNotes()
        } else if (oldToNewIndex.length > 0) {
            notes = NoteStore.withRemappedPaletteColour(notes, oldToNewIndex)
            selectedNote = selectedId === "" ? null : NoteStore.find(notes, selectedId)
            saveNotes()
        }
        appliedPalette = palette
    }

    function loadNotes() {
        try {
            const parsed = JSON.parse(Plasmoid.configuration.notesJson || "[]")
            const loadedNotes = Array.isArray(parsed)
                ? parsed.filter(function(note) { return note && typeof note === "object" && note.id !== undefined })
                : []
            notes = Plasmoid.configuration.formattedEditing === true
                ? NoteStore.migrateLegacyChecklists(loadedNotes)
                : loadedNotes
            if (JSON.stringify(notes) !== JSON.stringify(loadedNotes)) {
                saveNotes()
            }
        } catch (error) {
            console.warn("Hide Notes: ignoring malformed stored notes", error)
            notes = []
        }
        if (notes.length === 0) {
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
        if (Plasmoid.configuration.notesJson !== serialized) {
            Plasmoid.configuration.notesJson = serialized
        }
    }

    function updateConfiguration(key, value) {
        Plasmoid.configuration[key] = value
    }

    function scheduleSaveNotes() {
        saveDebounceTimer.restart()
    }

    function flushPendingEdits() {
        flushPendingEditsRequested()
        if (saveDebounceTimer.running) {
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
            text("Untitled note", "Новая заметка")
        )
        notes = [note].concat(notes)
        saveNotes()
        archiveDrawerOpen = false
        selectedNote = note
        selectedId = note.id
        showNotes()
        return note.id
    }

    function updateBody(id, body) {
        const existing = NoteStore.find(notes, id)
        if (!existing || existing.body === body) {
            return
        }
        const next = NoteStore.withBody(notes, id, body)
        const changed = NoteStore.find(next, id)
        if (!changed) {
            return
        }
        notes = next
        if (id === selectedId) {
            selectedNote = changed
        }
        scheduleSaveNotes()
    }

    function updateTitle(id, title, isLiveDraft) {
        const next = NoteStore.withTitle(
            notes,
            id,
            title,
            text("Untitled note", "Новая заметка"),
            isLiveDraft === true
        )
        const changed = NoteStore.find(next, id)
        if (!changed) {
            return
        }
        const prev = NoteStore.find(notes, id)
        if (prev && prev.title === changed.title) {
            return
        }
        notes = next
        if (id === selectedId) {
            selectedNote = changed
        }
        if (isLiveDraft === true) {
            scheduleSaveNotes()
        } else {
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
        if (id === selectedId) {
            selectedNote = changed
        }
        saveNotes()
    }

    function setColor(id, color) {
        const next = NoteStore.withColor(notes, id, color)
        notes = next
        selectedNote = id === selectedId ? NoteStore.find(next, id) : selectedNote
        scheduleSaveNotes()
    }

    function setCustomColor(id, customHex, customInk) {
        const next = NoteStore.withCustomColor(notes, id, customHex, customInk)
        const changed = NoteStore.find(next, id)
        if (!changed) {
            return
        }
        notes = next
        if (id === selectedId) {
            selectedNote = changed
        }
        scheduleSaveNotes()
    }

    function addCustomColorToPalette(noteId, hex) {
        const normalized = PaletteHelper.hexColour(hex)
        if (!normalized) {
            return
        }
        const nextPalette = PaletteHelper.append(palette, normalized)
        const json = PaletteHelper.toJson(nextPalette)
        if (Plasmoid.configuration.paletteJson !== json) {
            Plasmoid.configuration.paletteJson = json
        }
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
        if (id === selectedId) {
            selectedNote = changed
        }
        saveNotes()
    }

    function deleteNote(id) {
        notes = NoteStore.without(notes, id)
        if (selectedId === id) {
            selectedId = ""
            selectedNote = null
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

    function restoreArchivedNote(id, openAfterRestore) {
        const next = NoteStore.withRestored(notes, id)
        const restored = NoteStore.find(next, id)
        if (!restored) {
            return
        }
        notes = next
        if (undoArchiveId === id) {
            undoArchiveId = ""
            archiveUndoVisible = false
            archiveUndoTimer.stop()
        }
        saveNotes()
        if (openAfterRestore === true) {
            archiveDrawerOpen = false
            selectedNote = restored
            selectedId = id
            showNotes()
        }
    }

    function openArchive() {
        flushPendingEdits()
        selectedId = ""
        selectedNote = null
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
        selectedNote = null
        archiveDrawerOpen = false
        saveNotes()
        undoArchiveId = id
        archiveUndoVisible = true
        archiveUndoTimer.restart()
        showNotes(false)
    }

    function undoArchive() {
        if (undoArchiveId !== "") {
            restoreArchivedNote(undoArchiveId, false)
        }
    }

    function scheduleHiddenFanClose() {
        if (idleDisplayMode === "hidden" && selectedId === "" && !archiveDrawerOpen && !archiveUndoVisible) {
            hiddenFanCloseTimer.restart()
        }
    }

    function showNotes(activateWindow) {
        noteDialog.visible = true
        if (activateWindow !== false) {
            noteDialog.requestActivate()
        }
    }

    function closeNoteCard() {
        flushPendingEdits()
        selectedId = ""
        selectedNote = null
        if (keepSticksVisible || archiveDrawerOpen) {
            showNotes(false)
        } else {
            noteDialog.visible = false
        }
    }

    function applyIdleDisplayMode() {
        if (selectedId !== "" || archiveDrawerOpen) {
            return
        }
        if (keepSticksVisible) {
            Qt.callLater(function() {
                if (root.keepSticksVisible && root.selectedId === "" && !root.archiveDrawerOpen) {
                    root.showNotes(false)
                }
            })
        } else if (noteDialog.visible) {
            noteDialog.visible = false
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
        if (!note) {
            return
        }
        archiveDrawerOpen = false
        selectedNote = note
        selectedId = id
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
    onStickEdgeChanged: scheduleDialogEdgeAlignment()
    onAvailableScreenRectChanged: scheduleDialogEdgeAlignment()
    onScreenGeometryChanged: scheduleDialogEdgeAlignment()
    onXChanged: scheduleDialogEdgeAlignment()
    onYChanged: scheduleDialogEdgeAlignment()

    Timer {
        id: saveDebounceTimer
        interval: 180
        repeat: false
        onTriggered: root.saveNotes()
    }

    Timer {
        id: dialogEdgeAlignmentTimer
        interval: 16
        repeat: false
        onTriggered: root.alignDialogToScreenEdge()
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
                noteDialog.visible = false
            }
        }
    }

    compactRepresentation: Item {
        id: compactRoot
        readonly property int compactLength: Math.max(42, Math.min(112, root.activeNotes.length * 19 + 12))
        implicitWidth: root.horizontalSticks ? compactLength : 12
        implicitHeight: root.horizontalSticks ? 12 : compactLength

        Item {
            id: popupAnchor
            width: 1
            height: 1
            x: DockLayout.popupAnchorX(parent.width, root.stickEdge)
            y: DockLayout.popupAnchorY(parent.height, root.stickEdge)
            Component.onCompleted: root.dialogAnchor = popupAnchor
            Component.onDestruction: if (root.dialogAnchor === popupAnchor) root.dialogAnchor = null
        }

        Rectangle {
            id: compactStrip
            visible: root.showTrafficLight
            width: root.horizontalSticks ? parent.compactLength : 12
            height: root.horizontalSticks ? 12 : parent.compactLength
            x: DockLayout.compactX(parent.width, width, root.stickEdge)
            y: DockLayout.compactY(parent.height, height, root.stickEdge)
            radius: 6
            color: root.usesPlasmaAppearance ? Qt.darker(root.systemBackgroundColour, 1.16) : "#1d1d20"
            opacity: noteDialog.visible ? 0 : 0.94
            scale: noteDialog.visible ? 0.92 : 1

            Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }

            Column {
                visible: !root.horizontalSticks
                anchors.centerIn: parent
                spacing: 5
                Repeater {
                    model: root.activeNotes.slice(0, 8)
                    delegate: Rectangle {
                        required property var modelData
                        readonly property var tokens: root.surfaceTokensForColour(root.noteColour(modelData))
                        width: 7
                        height: 14
                        radius: 3
                        color: tokens.stick
                        Behavior on color { ColorAnimation { duration: 160 } }
                    }
                }
            }

            Row {
                visible: root.horizontalSticks
                anchors.centerIn: parent
                spacing: 5
                Repeater {
                    model: root.activeNotes.slice(0, 8)
                    delegate: Rectangle {
                        required property var modelData
                        readonly property var tokens: root.surfaceTokensForColour(root.noteColour(modelData))
                        width: 14
                        height: 7
                        radius: 3
                        color: tokens.stick
                        Behavior on color { ColorAnimation { duration: 160 } }
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: {
                root.compactPointerInside = true
                hiddenFanCloseTimer.stop()
                if (!noteDialog.visible) {
                    root.showNotes()
                }
            }
            onExited: {
                root.compactPointerInside = false
                root.scheduleHiddenFanClose()
            }
            onClicked: root.showNotes()
        }
    }

    Component {
        id: noteView

        Item {
            id: fullView
            readonly property int tabWidth: 180
            readonly property int tabHeight: 38
            readonly property int tabStart: 36
            readonly property int tabLength: tabWidth
            readonly property int deckLength: root.fixedNoteHeight
            readonly property int fanWidth: 210
            readonly property int fanHeight: Math.max(380, Math.min(root.screenGeometry.height > 0 ? root.screenGeometry.height - 80 : 800, tabStart + (root.visibleNotes.length + 1) * 44 + 48))
            readonly property int fanTabPitch: 44
            readonly property int firstHorizontalTabX: 0
            readonly property int tabX: root.opensRightToLeft ? width - tabWidth - 10 : 10
            readonly property int tabY: tabStart
            readonly property int archiveWidth: 400
            readonly property int archiveHeight: 430
            readonly property int cardWidth: root.selectedNoteWidth
            readonly property int cardHeight: root.selectedNoteHeight
            readonly property int cardX: 0
            readonly property int cardY: 0
            readonly property bool toastInFan: root.archiveUndoVisible && !root.archiveDrawerOpen && root.selectedId === ""

            implicitWidth: root.archiveDrawerOpen ? archiveWidth
                : (root.selectedId === ""
                    ? (toastInFan ? Math.max(fanWidth, archiveUndoToast.width + 32) : fanWidth)
                    : cardWidth)
            implicitHeight: root.archiveDrawerOpen ? archiveHeight
                : (root.selectedId === ""
                    ? fanHeight
                    : cardHeight)

            HoverHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onHoveredChanged: {
                    root.fanPointerInside = hovered
                    if (hovered) {
                        hiddenFanCloseTimer.stop()
                    } else {
                        root.scheduleHiddenFanClose()
                    }
                }
            }

            FanDeck {
                rootController: root
                viewRoot: fullView
                tabWidth: fullView.tabWidth
                tabHeight: fullView.tabHeight
                tabStart: fullView.tabStart
                fanTabPitch: fullView.fanTabPitch
                firstHorizontalTabX: fullView.firstHorizontalTabX
                tabX: fullView.tabX
                tabY: fullView.tabY
            }

            ArchiveDrawer {
                rootController: root
            }

            Rectangle {
                id: archiveUndoToast
                visible: fullView.toastInFan
                z: 70
                width: Math.max(136, undoRow.implicitWidth + 24)
                height: 34
                radius: 17
                x: root.horizontalSticks
                    ? Math.round((fullView.width - width) / 2)
                    : (root.opensRightToLeft ? 8 : fullView.width - width - 8)
                y: root.horizontalSticks
                    ? (root.stickEdge === "top" ? fullView.height - height - 6 : 6)
                    : fullView.height - height - 10
                color: root.usesPlasmaAppearance ? root.systemBackgroundColour : "#2b2b31"
                border.width: 1
                border.color: root.usesPlasmaAppearance ? root.actionIconBorder : "#62626c"
                opacity: visible ? 0.98 : 0

                Behavior on opacity { NumberAnimation { duration: 150 } }

                Row {
                    id: undoRow
                    anchors.centerIn: parent
                    spacing: 8
                    Text {
                        text: root.text("Archived", "В архиве")
                        color: root.usesPlasmaAppearance ? root.systemTextColour : "#f4f3f6"
                        font.family: root.noteFontFamily
                        font.pixelSize: 11
                    }
                    Text {
                        text: root.text("Undo", "Отменить")
                        color: root.usesPlasmaAppearance ? root.systemHighlightColour : "#fce795"
                        font.family: root.noteFontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.undoArchive()
                    Accessible.role: Accessible.Button
                    Accessible.name: root.text("Undo archive", "Отменить архивирование")
                }
            }

            NoteCard {
                rootController: root
                viewRoot: fullView
                tabWidth: fullView.tabWidth
                tabHeight: fullView.tabHeight
                tabStart: fullView.tabStart
                fanTabPitch: fullView.fanTabPitch
                cardWidth: fullView.cardWidth
                cardHeight: fullView.cardHeight
                cardX: fullView.cardX
                cardY: fullView.cardY
            }
        }
    }

    fullRepresentation: noteView

    PlasmaCore.Dialog {
        id: noteDialog
        visualParent: root.dialogAnchor || root
        type: PlasmaCore.Dialog.Dock
        flags: Qt.WindowStaysOnTopHint
        location: root.stickEdge === "left" ? PlasmaCore.Types.LeftEdge : PlasmaCore.Types.RightEdge
        backgroundHints: PlasmaCore.Dialog.NoBackground
        color: Qt.rgba(0, 0, 0, 0)
        hideOnWindowDeactivate: DockLayout.hidesDialogOnDeactivate(root.idleDisplayMode)
        visible: false
        width: mainItem ? mainItem.implicitWidth : 210
        height: mainItem ? mainItem.implicitHeight : 400

        onWidthChanged: root.scheduleDialogEdgeAlignment()
        onHeightChanged: root.scheduleDialogEdgeAlignment()
        onActiveChanged: {
            if (!active) {
                root.flushPendingEdits()
                if (root.keepSticksVisible && root.selectedId !== "") {
                    root.closeNoteCard()
                }
            }
        }
        onVisibleChanged: {
            if (visible) {
                root.scheduleDialogEdgeAlignment()
            } else {
                root.flushPendingEdits()
                root.selectedId = ""
                root.selectedNote = null
                root.archiveDrawerOpen = false
                root.fanPointerInside = false
            }
        }

        mainItem: Item {
            readonly property bool toastInFan: root.archiveUndoVisible && !root.archiveDrawerOpen && root.selectedId === ""
            readonly property int desiredWidth: root.archiveDrawerOpen ? 400
                : (root.selectedId === ""
                    ? (toastInFan ? 230 : 210)
                    : Math.max(210, root.selectedNoteWidth + 30))
            readonly property int desiredHeight: root.archiveDrawerOpen ? 430
                : (root.selectedId === ""
                    ? Math.max(380, Math.min(root.screenGeometry.height > 0 ? root.screenGeometry.height - 80 : 800, 36 + (root.visibleNotes.length + 1) * 44 + 48))
                    : Math.max(root.fixedNoteHeight, root.selectedNoteHeight + 30))

            implicitWidth: desiredWidth
            implicitHeight: desiredHeight
            width: desiredWidth
            height: desiredHeight

            Loader {
                anchors.fill: parent
                sourceComponent: noteView
            }
        }
    }
}
