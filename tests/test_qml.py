#!/usr/bin/env python3
import glob
import os
import sys
from PyQt6.QtCore import QPointF, Qt, QUrl, QtMsgType, qInstallMessageHandler
from PyQt6.QtQml import QQmlApplicationEngine, QQmlComponent
from PyQt6.QtQuick import QQuickItem, QQuickWindow
from PyQt6.QtTest import QTest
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
        elif filename == "configGeneral.qml":
            spinbox = obj.findChild(QQuickItem, "notePixelSize")
            assert obj.property("cfg_useSystemNoteFont") and spinbox.isEnabled()
            spinbox.setProperty("value", 19)
            spinbox.valueModified.emit()
            assert obj.property("cfg_noteFontSize") == 19
            assert obj.property("cfg_useSystemNoteFont"), "Pixel size must be independent of the font family"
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
    readonly property var selectedNote: selectedId === "" ? null : NoteStore.find(notes, selectedId)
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
    property int titleCommitCount: 0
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
        notes = NoteStore.withTitle(notes, id, t, "", draft === true)
        if (!draft) titleCommitCount += 1
    }}
    function updateBody(id, b) {{
        notes = NoteStore.withBody(notes, id, b)
    }}
    function setColor(id, c) {{
        notes = NoteStore.withColor(notes, id, c)
    }}
    function setCustomColor(id, hex, ink) {{
        notes = NoteStore.withCustomColor(notes, id, hex, ink)
    }}
    function addCustomColorToPalette(id, hex) {{
        palette = PaletteHelper.append(palette, hex)
    }}
    function updateConfiguration(key, value) {{
        if (key === "formattedEditing") formattedEditing = value
        if (key === "noteFontSize") noteFontSize = value
    }}
    function setRuled(id, r) {{ notes = NoteStore.withRuled(notes, id, r) }}
    function toggleMarkdownChecklist() {{}}
    function closeNoteCard() {{ flushPendingEditsRequested(); selectedId = "" }}
    function openNote(id) {{ flushPendingEditsRequested(); selectedId = id }}
    function createNote() {{}}
    function openArchive() {{ flushPendingEditsRequested(); selectedId = ""; archiveDrawerOpen = true }}
    function closeArchive() {{ archiveDrawerOpen = false }}
    function archiveNote(id) {{
        flushPendingEditsRequested()
        notes = NoteStore.withArchived(notes, id, new Date().toISOString())
        selectedId = ""
    }}
    function restoreArchivedNote(id) {{
        notes = NoteStore.withRestored(notes, id)
        openNote(id)
        archiveDrawerOpen = false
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
        def descendants(item):
            for child in item.childItems():
                yield child
                yield from descendants(child)

        def note_details():
            return harness_obj.property("selectedNote").toVariant()

        def click(item):
            assert item is not None and item.isVisible()
            center = QPointF(item.width() / 2, item.height() / 2)
            QTest.mouseClick(window, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier,
                             item.mapToScene(center).toPoint())

        window = QQuickWindow()
        window.resize(720, 520)
        harness_obj.setParent(window)
        harness_obj.setParentItem(window.contentItem())
        window.show()
        window.requestActivate()
        QTest.qWait(220)

        title_editor = harness_obj.findChild(QQuickItem, "hideNotesTitle")
        assert title_editor is not None, "The note title field is missing"
        assert title_editor.property("text") == "Initial Title"
        assert harness_obj.property("titleCommitCount") == 0

        title_editor.forceActiveFocus()
        QTest.keyClick(window, Qt.Key.Key_A, Qt.KeyboardModifier.ControlModifier)
        for key in (Qt.Key.Key_T, Qt.Key.Key_I, Qt.Key.Key_T, Qt.Key.Key_L, Qt.Key.Key_E):
            QTest.keyClick(window, key)
        assert note_details()["title"] == "title", "Keystrokes should save the title draft"
        assert note_details()["body"] == "Hello world"
        assert harness_obj.property("titleCommitCount") == 0
        QTest.keyClick(window, Qt.Key.Key_Return)
        assert note_details()["title"] == "title"
        assert note_details()["body"] == "Hello world"
        assert harness_obj.property("titleCommitCount") == 1, "Enter should commit the edited title exactly once"

        harness_obj.setCustomColor("n1", "#123456", None)
        assert note_details()["customColor"] == "#123456"
        harness_obj.openArchive()
        assert harness_obj.property("titleCommitCount") == 1, "Opening the archive must not recommit the title"
        QTest.qWait(220)
        archive_list = harness_obj.findChild(QQuickItem, "hideNotesArchiveList")
        assert archive_list is not None
        assert archive_list.property("count") == 1
        restore = next(
            item for item in descendants(archive_list)
            if item.objectName() == "hideNotesRestore" and item.isVisible()
        )
        center = QPointF(restore.width() / 2, restore.height() / 2)
        QTest.mouseClick(
            window, Qt.MouseButton.LeftButton, Qt.KeyboardModifier.NoModifier,
            restore.mapToScene(center).toPoint(),
        )
        assert harness_obj.property("selectedId") == "n2", "Restore must open the archived note"
        assert not harness_obj.property("archiveDrawerOpen")
        assert not note_details()["archived"]
        assert note_details()["archivedAt"] is None
        assert note_details()["body"] == "Old"
        assert title_editor.property("text") == "Archived Note"

        harness_obj.openNote("n1")
        assert title_editor.property("text") == "title"
        assert note_details()["body"] == "Hello world"
        title_editor.forceActiveFocus()
        QTest.keyClick(window, Qt.Key.Key_A, Qt.KeyboardModifier.ControlModifier)
        app.clipboard().setText("İstanbul notu")
        QTest.keyClick(window, Qt.Key.Key_V, Qt.KeyboardModifier.ControlModifier)
        save_title = harness_obj.findChild(QQuickItem, "saveNoteTitle")
        click(save_title)
        assert harness_obj.property("titleCommitCount") == 2, "The save button must commit once"
        harness_obj.openNote("n2")
        assert title_editor.property("text") == "Archived Note"
        harness_obj.openNote("n1")
        assert title_editor.property("text") == "İstanbul notu"

        note_editor = harness_obj.findChild(QQuickItem, "hideNotesEditor")
        source_editor = note_editor.property("textEditor")
        mode_button = harness_obj.findChild(QQuickItem, "toggleMarkdownPreview")
        contents = ("Plain  text  \n\nhttps://example.test/?q=notes&keep=1\n"
                    "[Explicit link](https://example.test/guide)\n\n**Bold**\n")
        source_editor.forceActiveFocus()
        QTest.keyClick(window, Qt.Key.Key_A, Qt.KeyboardModifier.ControlModifier)
        app.clipboard().setText(contents)
        QTest.keyClick(window, Qt.Key.Key_V, Qt.KeyboardModifier.ControlModifier)
        assert note_details()["body"] == contents, "Pasting plain text must preserve spelling and spaces"
        click(mode_button)
        assert note_editor.property("showingPreview") and note_details()["body"] == contents
        click(note_editor.findChild(QQuickItem, "hideNotesMarkdownPreview"))
        assert source_editor.hasActiveFocus() and not note_editor.property("showingPreview")
        QTest.keyClick(window, Qt.Key.Key_End, Qt.KeyboardModifier.ControlModifier)
        QTest.keyClick(window, Qt.Key.Key_X)
        edited = contents + "x"
        assert note_details()["body"] == edited
        QTest.keyClick(window, Qt.Key.Key_Escape)
        assert note_editor.property("showingPreview")
        click(mode_button)
        assert not note_editor.property("showingPreview") and note_details()["body"] == edited
        assert source_editor.property("text") == edited
        click(mode_button)
        assert note_editor.property("showingPreview") and note_details()["body"] == edited
        harness_obj.openNote("n2")
        assert note_details()["body"] == "Old"
        harness_obj.openNote("n1")
        assert note_details()["body"] == edited

        QTest.keyClick(window, Qt.Key.Key_F, Qt.KeyboardModifier.ControlModifier)
        assert note_editor.property("searchOpen")
        search = note_editor.findChild(QQuickItem, "hideNotesSearchInput")
        counter = note_editor.findChild(QQuickItem, "hideNotesSearchCounter")
        search.setProperty("text", "example.test")
        app.processEvents()
        assert counter.property("text") == "1 / 2"
        assert source_editor.property("selectionStart") == edited.index("example.test")
        QTest.keyClick(window, Qt.Key.Key_Return)
        app.processEvents()
        assert counter.property("text") == "2 / 2"
        assert source_editor.property("selectionStart") == edited.rindex("example.test")
        QTest.keyClick(window, Qt.Key.Key_Return)
        assert counter.property("text") == "1 / 2"
        QTest.keyClick(window, Qt.Key.Key_Return, Qt.KeyboardModifier.ShiftModifier)
        assert counter.property("text") == "2 / 2"
        QTest.keyClick(window, Qt.Key.Key_Escape)
        assert not note_editor.property("searchOpen")
        assert note_editor.property("showingPreview") and note_details()["body"] == edited

        click(harness_obj.findChild(QQuickItem, "noteSettingsToggle"))
        QTest.qWait(220)
        click(harness_obj.findChild(QQuickItem, "increaseNoteFont"))
        assert harness_obj.property("noteFontSize") == 13
        assert source_editor.property("font").pixelSize() == 13
        assert title_editor.property("font").pixelSize() == 17

        window.close()
        window.deleteLater()
        print("INTEGRATION HARNESS OK: title edit and save, archive restore, exact Markdown round trip, search, pixel size")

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
