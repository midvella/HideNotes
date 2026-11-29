#!/usr/bin/env python3
import glob
import os
import sys
from PyQt6.QtCore import QUrl, QtMsgType, qInstallMessageHandler
from PyQt6.QtQml import QQmlApplicationEngine, QQmlComponent
from PyQt6.QtWidgets import QApplication

qml_warnings = []

def msg_handler(mode, context, message):
    if mode in (QtMsgType.QtWarningMsg, QtMsgType.QtCriticalMsg, QtMsgType.QtFatalMsg):
        if any(benign in message for benign in ("QFontDatabase", "Wayland", "platform plugin", "installEventFilter")):
            return
        qml_warnings.append(f"{mode.name}: {message}")

qInstallMessageHandler(msg_handler)

app = QApplication(sys.argv)
engine = QQmlApplicationEngine()

ui_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "contents", "ui"))
config_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "contents", "config"))

qml_files = sorted(glob.glob(os.path.join(ui_dir, "*.qml"))) + sorted(glob.glob(os.path.join(config_dir, "*.qml")))

errors = []
for path in qml_files:
    comp = QQmlComponent(engine, QUrl.fromLocalFile(path))
    if comp.isError():
        for err in comp.errors():
            errors.append(f"{os.path.basename(path)}: {err.toString()}")
    else:
        print(f"COMPILED OK: {os.path.relpath(path, os.path.dirname(ui_dir))}")

standalone_tests = [
    ("VectorIcon.qml", {"glyph": "palette", "width": 16, "height": 16}),
    ("ActionIconButton.qml", {"glyph": "archive", "width": 30, "height": 30}),
    ("InlineColorPicker.qml", {"colorHex": "#1e293b"}),
    ("ArchiveConfirmOverlay.qml", {"language": "tr"}),
    ("NoteEditor.qml", {"noteId": "n1", "markdown": "- [ ] Item 1\n> Quote", "formattedEditing": True, "width": 400, "height": 300}),
    ("configGeneral.qml", {}),
]

for filename, props in standalone_tests:
    comp = QQmlComponent(engine, QUrl.fromLocalFile(os.path.join(ui_dir, filename)))
    if comp.isError():
        errors.append(f"INSTANTIATE {filename}: {[e.toString() for e in comp.errors()]}")
        continue
    obj = comp.createWithInitialProperties(props)
    if obj is None:
        errors.append(f"INSTANTIATE {filename}: returned None -> {[e.toString() for e in comp.errors()]}")
    else:
        if filename == "InlineColorPicker.qml":
            assert obj.property("currentHex") == "#1e293b"
            assert obj.property("resolvedInk") == "#faf8f5"
        elif filename == "NoteEditor.qml":
            assert obj.property("taskControlCount") == 1
        obj.deleteLater()
        print(f"INSTANTIATED OK: {filename}")

# Interactive integration harness for FanDeck, NoteCard, and ArchiveDrawer
harness_qml = f"""
import QtQuick
import "file://{ui_dir}/js/PaletteHelper.js" as PaletteHelper
import "file://{ui_dir}/js/NoteStore.js" as NoteStore
import "file://{ui_dir}/js/Translations.js" as Translations
import "file://{ui_dir}/js/DockLayout.js" as DockLayout
import "file://{ui_dir}"

Item {{
    id: harness
    width: 720
    height: 520

    property var palette: PaletteHelper.defaultPalette()
    property var notes: [
        NoteStore.welcomeNote("n1", "Initial Title", "Hello world"),
        {{ id: "n2", title: "Archived Note", body: "Old", color: 8, customColor: null, customInk: null, pinned: false, archived: true, archivedAt: "2026-11-29T10:00:00.000Z", checklist: [], width: null, height: null, ruled: false }}
    ]
    property string selectedId: "n1"
    property var selectedNote: notes[0]
    property string language: "tr"
    property string stickEdge: "right"
    property bool horizontalSticks: false
    property bool showStickTitles: true
    property bool opensRightToLeft: true
    property bool usesPlasmaAppearance: false
    property bool usePlasmaIconTheme: false
    property bool formattedEditing: false
    property color systemBackgroundColour: "#202020"
    property color systemHighlightColour: "#3daee9"
    property color actionIconColour: "#667784"
    property color actionIconBorder: "#d3dce3"
    property string noteFontFamily: "Noto Sans"
    property int noteFontSize: 12
    property int iconSizeXs: 16
    property int addIconSize: 22
    property int cardActionIconSize: 16
    property string hoveredId: ""
    property string draggingNoteId: ""
    property bool dragActive: false
    property bool archiveDrawerOpen: false
    property bool compactPointerInside: false
    property bool fanPointerInside: false
    property bool savingPending: false
    readonly property var activeNotes: notes.filter(function(n) {{ return n.archived !== true }})
    readonly property var archivedNotes: notes.filter(function(n) {{ return n.archived === true }})
    readonly property var visibleNotes: activeNotes
    readonly property var cardNavigationNotes: visibleNotes

    signal flushPendingEditsRequested()

    function text(e, r) {{ return Translations.text(language, e, r) }}
    function displayTitle(n) {{
        const raw = n && typeof n.title === "string" ? n.title.trim() : ""
        return raw.length > 0 ? raw : text("Untitled note", "")
    }}
    function colour(i) {{ return palette[((i % palette.length) + palette.length) % palette.length] }}
    function noteColour(n) {{
        if (n && n.customColor) {{
            const t = PaletteHelper.surfaceTokens(n.customColor, n.customInk, null)
            return {{ paper: t.paper, ink: t.ink, dash: t.dash }}
        }}
        return colour(n ? n.color : 0)
    }}
    function surfaceTokensForColour(e) {{ return PaletteHelper.surfaceTokens(e.paper, e.ink, e.dash) }}
    function dragVisualIndex(id, idx) {{ return idx }}
    function draggedStickX(id, f, w) {{ return f }}
    function draggedStickY(id, f, h) {{ return f }}
    function beginStickDrag() {{}}
    function updateStickDrag() {{}}
    function endStickDrag() {{}}
    function cancelStickDrag() {{}}
    function consumeSuppressedStickClick() {{ return false }}
    function archiveDateLabel(v) {{ return "29.11.2026 10:00" }}
    function noteById(id) {{ return NoteStore.find(notes, id) }}
    function updateTitle(id, t, draft) {{
        notes = NoteStore.withTitle(notes, id, t, text("Untitled note", ""), draft === true)
        if (id === selectedId) selectedNote = NoteStore.find(notes, id)
    }}
    function updateBody(id, b) {{
        notes = NoteStore.withBody(notes, id, b)
        if (id === selectedId) selectedNote = NoteStore.find(notes, id)
    }}
    function setColor(id, c) {{
        notes = NoteStore.withColor(notes, id, c)
        if (id === selectedId) selectedNote = NoteStore.find(notes, id)
    }}
    function setCustomColor(id, hex, ink) {{
        notes = NoteStore.withCustomColor(notes, id, hex, ink)
        if (id === selectedId) selectedNote = NoteStore.find(notes, id)
    }}
    function addCustomColorToPalette(id, hex) {{
        palette = PaletteHelper.append(palette, hex)
    }}
    function updateConfiguration(k, v) {{}}
    function setRuled(id, r) {{ notes = NoteStore.withRuled(notes, id, r) }}
    function toggleMarkdownChecklist() {{}}
    function closeNoteCard() {{ flushPendingEditsRequested(); selectedId = ""; selectedNote = null }}
    function openNote(id) {{ selectedNote = noteById(id); selectedId = id }}
    function createNote() {{}}
    function openArchive() {{ flushPendingEditsRequested(); selectedId = ""; selectedNote = null; archiveDrawerOpen = true }}
    function closeArchive() {{ archiveDrawerOpen = false }}
    function archiveNote(id) {{
        flushPendingEditsRequested()
        notes = NoteStore.withArchived(notes, id, new Date().toISOString())
        selectedId = ""
        selectedNote = null
    }}
    function restoreArchivedNote(id, openAfter) {{
        notes = NoteStore.withRestored(notes, id)
        if (openAfter) {{ archiveDrawerOpen = false; openNote(id) }}
    }}
    function deleteNote(id) {{ notes = NoteStore.without(notes, id) }}
    function clearArchivedNotes() {{ notes = NoteStore.withoutArchived(notes) }}

    FanDeck {{
        id: fanDeck
        rootController: harness
        viewRoot: harness
        tabWidth: 34; tabHeight: 112; tabStart: 82; fanTabPitch: 112
        firstHorizontalTabX: 82; tabX: harness.width - 34; tabY: 82
    }}
    NoteCard {{
        id: noteCard
        rootController: harness
        viewRoot: harness
        tabWidth: 34; tabHeight: 112; tabStart: 82; fanTabPitch: 112
        cardWidth: 640; cardHeight: 480; cardX: 0; cardY: 0
    }}
    ArchiveDrawer {{
        id: archiveDrawer
        rootController: harness
    }}

    function runHarnessChecks() {{
        // 1. Live title update without Enter
        updateTitle("n1", "Otomatik Başlık", true)
        if (selectedNote.title !== "Otomatik Başlık") return "Title live draft failed"
        // 2. Custom per-note colour
        setCustomColor("n1", "#123456", null)
        if (selectedNote.customColor !== "#123456") return "Custom colour failed"
        // 3. Archive & restore flow
        archiveNote("n1")
        if (activeNotes.length !== 0 || archivedNotes.length !== 2) return "Archive failed"
        openArchive()
        if (!archiveDrawer.visible) return "Archive drawer failed to open"
        restoreArchivedNote("n1", true)
        if (activeNotes.length !== 1 || selectedId !== "n1" || archiveDrawer.visible) return "Restore failed"
        return "OK"
    }}
}}
"""

comp = QQmlComponent(engine)
comp.setData(harness_qml.encode(), QUrl.fromLocalFile(os.path.join(ui_dir, "harness_test.qml")))
if comp.isError():
    errors.append(f"HARNESS: {[e.toString() for e in comp.errors()]}")
else:
    harness_obj = comp.create()
    if harness_obj is None:
        errors.append(f"HARNESS create failed: {[e.toString() for e in comp.errors()]}")
    else:
        res = harness_obj.runHarnessChecks()
        assert res == "OK", f"Harness check failed: {res}"
        harness_obj.deleteLater()
        print("INTEGRATION HARNESS OK: FanDeck + NoteCard + ArchiveDrawer")

app.processEvents()

if errors:
    print("\nQML ERRORS:")
    for e in errors:
        print(" ", e)
    sys.exit(1)

if qml_warnings:
    print("\nQML RUNTIME WARNINGS:")
    for w in qml_warnings:
        print(" ", w)
    sys.exit(1)

print("\nAll Hide Notes QML compilation, instantiation, and integration checks passed!")
