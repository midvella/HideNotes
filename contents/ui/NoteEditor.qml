import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "js/MarkdownHelper.js" as MarkdownHelper

Item {
    id: control

    property bool formattedEditing: true
    property string noteId: ""
    property string markdown: ""
    property color paperColor: "#fff4c7"
    property color inkColor: "#27323a"
    property color selectionColor: Qt.rgba(0.16, 0.14, 0.11, 0.22)
    property color selectedTextColor: "#ffffff"
    property color ruledLineColor: "#9a8f6a"
    property real ruledLineOpacity: 0.18
    property color bubbleColor: "#fff7d6"
    property color bubbleBorderColor: "#c8bf9d"
    property color actionIconColor: "#667784"
    property color actionIconBorder: "#d3dce3"
    property color tooltipBg: "#2e3640"
    property color tooltipFg: "#f5f7fa"
    property string noteFontFamily: "Noto Sans"
    property int noteFontSize: 12
    property bool ruled: false
    property bool usePlasmaIconTheme: false
    property string placeholderText: "Start writing…"
    property string boldText: "Bold"
    property string italicText: "Italic"
    property string strikethroughText: "Strikethrough"
    property string quoteText: "Quote"
    property string checklistText: "Checklist"
    property string toggleTaskPrefix: "Toggle task: "
    property string previewEditText: "Edit note text"
    property string findText: "Find in note"
    property string previousMatchText: "Previous match"
    property string nextMatchText: "Next match"
    property string closeSearchText: "Close search"
    property string noMatchesText: "No matches"
    property string searchLanguage: "en"

    readonly property real taskControlSize: Math.max(14, Math.min(15, Math.round(noteFontSize * 1.2)))

    property alias textEditor: editor
    property alias scrollViewport: editorViewport
    readonly property bool showingPreview: formattedEditing && !editing && !searchOpen
    readonly property int taskControlCount: showingPreview ? preview.checklistEntries.length : 0
    readonly property bool bubbleVisible: formatBubble.hasSelection

    property bool editing: false
    property string sourceMarkdown: ""
    property bool searchOpen: false
    property int searchMatchIndex: -1
    readonly property var searchMatches: searchOpen ? findMatches(sourceMarkdown, searchInput.text) : []
    readonly property int searchMatchCount: searchMatches.length

    signal markdownEdited(string markdown, string editedNoteId)
    signal checklistToggled(int taskIndex, string editedNoteId)

    clip: true

    function loadMarkdown() {
        if (!editor || (editor.loadedNoteId === noteId && sourceMarkdown === markdown)) {
            return
        }
        const changedNote = editor.loadedNoteId !== noteId
        const previousCursor = editor.cursorPosition
        editor.loadingStoredText = true
        editor.loadedNoteId = noteId
        editor.text = markdown
        sourceMarkdown = markdown
        if (changedNote) {
            searchOpen = false
            searchMatchIndex = -1
            searchInput.text = ""
            editor.cursorPosition = 0
            editorViewport.contentY = 0
            previewViewport.contentY = 0
            editing = false
        } else {
            editor.cursorPosition = Math.min(previousCursor, editor.length)
        }
        editor.loadingStoredText = false
    }

    function focusEditor() {
        editing = true
        editor.forceActiveFocus()
    }

    function findMatches(source, query) {
        const matches = []
        if (query === "") {
            return matches
        }
        if (searchLanguage === "tr") {
            const foldTurkish = function(text) {
                return text.replace(/[Iİ]/g, function(letter) { return letter === "I" ? "ı" : "i" })
            }
            source = foldTurkish(source)
            query = foldTurkish(query)
        }
        const pattern = new RegExp(query.replace(/[.*+?^$\{\}()|[\]\\]/g, "\\$&"), "giu")
        let match
        while ((match = pattern.exec(source)) !== null) {
            matches.push({ start: match.index, end: match.index + match[0].length })
        }
        return matches
    }

    function openSearch() {
        searchOpen = true
        searchInput.forceActiveFocus()
        searchInput.selectAll()
        if (searchMatchIndex < 0) {
            selectSearchMatch(0)
        }
    }

    function closeSearch() {
        searchOpen = false
        searchMatchIndex = -1
        editor.deselect()
        if (editing || !formattedEditing) {
            focusEditor()
        } else {
            previewFocus.forceActiveFocus()
        }
    }

    function stepSearchMatch(direction) {
        const index = searchMatchIndex < 0
            ? (direction > 0 ? 0 : searchMatchCount - 1)
            : searchMatchIndex + direction
        selectSearchMatch(index)
    }

    function refreshSearchSelection() {
        if (!searchOpen) {
            return
        }
        if (editor.activeFocus) {
            searchMatchIndex = -1
        } else {
            selectSearchMatch(0)
        }
    }

    function selectSearchMatch(index) {
        const count = searchMatches.length
        if (count === 0) {
            searchMatchIndex = -1
            editor.deselect()
            return
        }
        searchMatchIndex = (index + count) % count
        const match = searchMatches[searchMatchIndex]
        editor.select(match.start, match.end)
        Qt.callLater(revealSearchMatch)
    }

    function revealSearchMatch() {
        if (!searchOpen || searchMatchIndex < 0) {
            return
        }
        const match = searchMatches[searchMatchIndex]
        const first = editor.positionToRectangle(match.start)
        const last = editor.positionToRectangle(match.end)
        const top = first.y - editor.topPadding
        const bottom = last.y + last.height + editor.bottomPadding
        let offset = editorViewport.contentY
        if (top < offset || bottom - top > editorViewport.height) {
            offset = top
        } else if (bottom > offset + editorViewport.height) {
            offset = bottom - editorViewport.height
        }
        const limit = Math.max(editorViewport.originY,
            editorViewport.originY + editorViewport.contentHeight - editorViewport.height)
        editorViewport.contentY = Math.max(editorViewport.originY, Math.min(limit, offset))
    }

    function showPreview() {
        if (!formattedEditing) {
            return
        }
        editing = false
    }

    function publishEdit() {
        if (editor.loadingStoredText || editor.loadedNoteId === "" || editor.loadedNoteId !== noteId || editor.text === sourceMarkdown) {
            return
        }
        const editedId = editor.loadedNoteId
        sourceMarkdown = editor.text
        markdownEdited(sourceMarkdown, editedId)
    }

    function replaceSelection(start, end, replacement) {
        if (editor.getText(start, end) === replacement) {
            return
        }
        editor.select(start, end)
        if (editor.cursorSelection !== undefined) {
            editor.cursorSelection.text = replacement
        } else {
            editor.loadingStoredText = true
            editor.remove(start, end)
            editor.insert(start, replacement)
            editor.loadingStoredText = false
            publishEdit()
        }
    }

    function applyInlineMarker(marker) {
        if (!editor.selectedText.length) {
            return
        }
        const selected = editor.selectedText
        const start = editor.selectionStart
        const end = editor.selectionEnd
        const selection = MarkdownHelper.inlineMarkerEdit(editor.text, start, end, marker)
        if (selection.text === selected && selection.start === start && selection.end === end) {
            return
        }
        focusEditor()
        replaceSelection(selection.start, selection.end, selection.text)
        editor.select(selection.selectionStart, selection.selectionEnd)
    }

    function applyBlockMarker(marker) {
        if (!editor.selectedText.length) {
            return
        }
        const range = MarkdownHelper.visualBlockRange(editor.text, editor.selectionStart, editor.selectionEnd)
        const replacement = MarkdownHelper.toggleBlockMarker(editor.getText(range.start, range.end), marker)
        if (replacement.length === 0) {
            return
        }
        focusEditor()
        replaceSelection(range.start, range.end, replacement)
        editor.select(range.start, range.start + replacement.length)
    }

    function applyBold() {
        if (boldAction.enabled) {
            boldAction.trigger()
        }
    }

    function applyItalic() {
        if (italicAction.enabled) {
            italicAction.trigger()
        }
    }

    function applyStrikethrough() {
        if (strikeAction.enabled) {
            strikeAction.trigger()
        }
    }

    function requestChecklistToggle(taskIndex) {
        const editedId = editor.loadedNoteId
        if (editedId !== "" && editedId === noteId) {
            checklistToggled(taskIndex, editedId)
        }
    }

    onNoteIdChanged: loadMarkdown()
    onMarkdownChanged: loadMarkdown()
    onFormattedEditingChanged: editing = false
    onNoteFontSizeChanged: editor.documentLayoutRevision += 1
    onNoteFontFamilyChanged: editor.documentLayoutRevision += 1
    onWidthChanged: editor.documentLayoutRevision += 1
    onSearchMatchesChanged: Qt.callLater(refreshSearchSelection)
    Component.onCompleted: loadMarkdown()

    Keys.onEscapePressed: function(event) {
        event.accepted = control.searchOpen
        if (event.accepted) {
            control.closeSearch()
        }
    }

    Shortcut {
        sequences: [StandardKey.Find]
        enabled: control.visible && control.noteId !== ""
        onActivated: control.openSearch()
    }

    Shortcut {
        sequence: "F3"
        enabled: control.visible && control.searchOpen
        onActivated: control.stepSearchMatch(1)
    }

    Shortcut {
        sequence: "Shift+F3"
        enabled: control.visible && control.searchOpen
        onActivated: control.stepSearchMatch(-1)
    }

    component FindButton: ActionIconButton {
        Layout.preferredWidth: 28
        Layout.preferredHeight: 28
        glyphSize: 14
        glyphColor: control.actionIconColor
        outlineColor: control.actionIconBorder
        hoverFill: Qt.rgba(control.inkColor.r, control.inkColor.g, control.inkColor.b, 0.1)
        usePlasmaIconTheme: control.usePlasmaIconTheme
        tooltipBg: control.tooltipBg
        tooltipFg: control.tooltipFg
        tooltipBorder: control.bubbleBorderColor
        tooltipBelow: true
        tooltipAlignRight: true
        Accessible.name: tooltipText
    }

    RowLayout {
        id: searchBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 30
        spacing: 4
        visible: control.searchOpen
        z: 24

        TextField {
            id: searchInput
            objectName: "hideNotesSearchInput"
            Layout.fillWidth: true
            Layout.fillHeight: true
            selectByMouse: true
            placeholderText: control.findText
            Accessible.name: control.findText
            selectionColor: control.selectionColor
            selectedTextColor: control.selectedTextColor
            placeholderTextColor: Qt.rgba(control.inkColor.r, control.inkColor.g, control.inkColor.b, 0.55)
            color: control.inkColor
            leftPadding: 8
            rightPadding: 8
            font.family: control.noteFontFamily
            font.pixelSize: Math.max(12, control.noteFontSize)

            background: Rectangle {
                radius: 6
                color: control.bubbleColor
                border.width: 1
                border.color: searchInput.activeFocus ? control.actionIconColor : control.bubbleBorderColor
            }

            Keys.onPressed: function(event) {
                if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && !inputMethodComposing) {
                    control.stepSearchMatch(event.modifiers & Qt.ShiftModifier ? -1 : 1)
                    event.accepted = true
                }
            }
        }

        Text {
            objectName: "hideNotesSearchCounter"
            color: control.inkColor
            font.family: control.noteFontFamily
            font.pixelSize: 11
            text: searchInput.text === "" ? ""
                : control.searchMatchCount === 0 ? control.noMatchesText
                : (control.searchMatchIndex + 1) + " / " + control.searchMatchCount
        }

        FindButton {
            objectName: "hideNotesPreviousMatch"
            glyph: "caret-up"
            enabled: control.searchMatchCount > 0
            tooltipText: control.previousMatchText
            onClicked: control.stepSearchMatch(-1)
        }

        FindButton {
            objectName: "hideNotesNextMatch"
            glyph: "caret-down"
            enabled: control.searchMatchCount > 0
            tooltipText: control.nextMatchText
            onClicked: control.stepSearchMatch(1)
        }

        FindButton {
            glyph: "x"
            tooltipText: control.closeSearchText
            onClicked: control.closeSearch()
        }
    }

    Item {
        id: ruledPaper
        anchors.fill: parent
        anchors.topMargin: control.searchOpen ? searchBar.height + 6 : 0
        visible: control.ruled
        clip: true

        Repeater {
            model: Math.ceil(ruledPaper.height / 28) + 1
            delegate: Rectangle {
                required property int index
                x: 0
                y: 24 + index * 28 - (control.showingPreview ? previewViewport.contentY : editorViewport.contentY) % 28
                width: ruledPaper.width
                height: 1
                color: control.ruledLineColor
                opacity: control.ruledLineOpacity
            }
        }
    }

    Flickable {
        id: editorViewport
        objectName: "noteScrollViewport"
        anchors.fill: parent
        anchors.topMargin: control.searchOpen ? searchBar.height + 6 : 0
        visible: !control.showingPreview
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick
        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
            width: 10
        }

        TextArea.flickable: TextArea {
            id: editor
            objectName: "hideNotesSourceEditor"
            z: 1
            textFormat: TextEdit.PlainText
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            selectByKeyboard: true
            persistentSelection: true
            font.pixelSize: control.noteFontSize
            font.family: control.noteFontFamily
            leftPadding: 0
            rightPadding: 16
            topPadding: 8
            bottomPadding: 8
            placeholderText: control.placeholderText
            placeholderTextColor: Qt.rgba(control.inkColor.r, control.inkColor.g, control.inkColor.b, 0.45)
            color: control.inkColor
            selectionColor: control.selectionColor
            selectedTextColor: control.selectedTextColor
            background: Rectangle { color: "transparent" }

            property bool loadingStoredText: false
            property string loadedNoteId: ""
            property int documentLayoutRevision: 0

            onTextChanged: control.publishEdit()
            onContentHeightChanged: documentLayoutRevision += 1
            onActiveFocusChanged: {
                if (!activeFocus && control.editing && !control.searchOpen) {
                    control.showPreview()
                }
            }
            Keys.onEscapePressed: function(event) {
                if (control.searchOpen) {
                    control.closeSearch()
                    event.accepted = true
                } else if (control.formattedEditing) {
                    control.showPreview()
                    event.accepted = true
                } else {
                    event.accepted = false
                }
            }
        }
    }

    FocusScope {
        id: previewFocus
        anchors.fill: parent
        visible: control.showingPreview
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: control.previewEditText
        Accessible.onPressAction: control.focusEditor()
        Keys.onReturnPressed: control.focusEditor()
        Keys.onEnterPressed: control.focusEditor()
        Keys.onSpacePressed: control.focusEditor()

        Flickable {
            id: previewViewport
            anchors.fill: parent
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
                width: 10
            }

            TextArea.flickable: TextArea {
                id: preview
                objectName: "hideNotesMarkdownPreview"
                readOnly: true
                activeFocusOnPress: false
                selectByMouse: false
                selectByKeyboard: false
                textFormat: TextEdit.MarkdownText
                text: MarkdownHelper.previewMarkdown(control.sourceMarkdown)
                wrapMode: TextEdit.Wrap
                font.pixelSize: control.noteFontSize
                font.family: control.noteFontFamily
                leftPadding: 0
                rightPadding: 16
                topPadding: 8
                bottomPadding: 8
                placeholderText: control.placeholderText
                placeholderTextColor: editor.placeholderTextColor
                color: control.inkColor
                background: null
                property int documentLayoutRevision: 0
                readonly property var decorations: {
                    text
                    return MarkdownHelper.extractDecorations(control.sourceMarkdown, getText(0, length))
                }
                readonly property var checklistEntries: decorations.checklists
                readonly property var quoteEntries: decorations.quotes
                onContentHeightChanged: documentLayoutRevision += 1
            }

            MouseArea {
                z: 1
                width: previewViewport.width
                height: Math.max(previewViewport.height, previewViewport.contentHeight)
                cursorShape: Qt.IBeamCursor
                acceptedButtons: Qt.LeftButton
                onClicked: control.focusEditor()
            }
        }
    }

    Item {
        anchors.fill: parent
        visible: control.showingPreview
        clip: true
        z: 4

        Repeater {
            model: preview.quoteEntries

            delegate: Rectangle {
                required property var modelData
                readonly property rect charRect: {
                    preview.documentLayoutRevision
                    control.noteFontSize
                    control.noteFontFamily
                    const pos = Math.max(0, Math.min(modelData.position, preview.length))
                    return preview.positionToRectangle(pos)
                }
                x: Math.max(1, charRect.x - 12)
                y: (charRect.y - previewViewport.contentY) + 1
                width: 3
                height: Math.max(16, charRect.height - 2)
                radius: 2
                color: control.inkColor
                opacity: 0.48
                visible: y + height >= 0 && y <= parent.height
            }
        }
    }

    Item {
        anchors.fill: parent
        clip: true
        visible: control.showingPreview
        z: 8

        Repeater {
            model: preview.checklistEntries

            delegate: FocusScope {
                id: taskBlock
                required property var modelData
                objectName: "notionTaskBlock-" + modelData.taskIndex

                readonly property rect charRect: {
                    preview.documentLayoutRevision
                    control.noteFontSize
                    control.noteFontFamily
                    const pos = Math.max(0, Math.min(taskBlock.modelData.position, preview.length))
                    return preview.positionToRectangle(pos)
                }
                readonly property real textX: charRect.x
                readonly property real textY: charRect.y - previewViewport.contentY
                readonly property real textHeight: charRect.height
                readonly property real rowHeight: Math.max(22, textHeight + 4)
                readonly property real coverWidth: Math.min(36, Math.max(18, textX - 4))

                x: Math.max(0, textX - coverWidth - 4)
                y: textY - Math.max(1, (rowHeight - textHeight) / 2)
                width: coverWidth
                height: rowHeight
                activeFocusOnTab: true
                visible: y + height >= 0 && y <= parent.height && textX > 16
                Accessible.role: Accessible.CheckBox
                Accessible.name: control.toggleTaskPrefix + taskBlock.modelData.label
                Accessible.checked: taskBlock.modelData.checked
                Accessible.onPressAction: control.requestChecklistToggle(taskBlock.modelData.taskIndex)

                Rectangle {
                    anchors.fill: parent
                    color: control.paperColor
                }

                Rectangle {
                    id: taskToggle
                    objectName: "notionTaskToggle-" + taskBlock.modelData.taskIndex
                    width: control.taskControlSize
                    height: control.taskControlSize
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    radius: 5
                    color: taskBlock.modelData.checked ? control.inkColor : "transparent"
                    border.width: taskBlock.activeFocus ? 2 : 1
                    border.color: control.inkColor
                    Behavior on color { ColorAnimation { duration: 130 } }

                    VectorIcon {
                        anchors.centerIn: parent
                        width: 9
                        height: 9
                        visible: taskBlock.modelData.checked
                        glyph: "check"
                        color: control.paperColor
                        usePlasmaIconTheme: control.usePlasmaIconTheme
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPressed: taskBlock.forceActiveFocus()
                    onClicked: control.requestChecklistToggle(taskBlock.modelData.taskIndex)
                }

                Keys.onPressed: function(event) {
                    if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        control.requestChecklistToggle(taskBlock.modelData.taskIndex)
                        event.accepted = true
                    }
                }
            }
        }
    }

    Action {
        id: boldAction
        text: control.boldText
        enabled: control.formattedEditing && !control.showingPreview && !control.searchOpen && editor.selectedText.length > 0
        onTriggered: control.applyInlineMarker("**")
    }

    Action {
        id: italicAction
        text: control.italicText
        enabled: boldAction.enabled
        onTriggered: control.applyInlineMarker("*")
    }

    Action {
        id: strikeAction
        text: control.strikethroughText
        enabled: boldAction.enabled
        onTriggered: control.applyInlineMarker("~~")
    }

    Shortcut {
        sequence: StandardKey.Bold
        context: Qt.WindowShortcut
        enabled: editor.activeFocus && boldAction.enabled
        onActivated: control.applyBold()
    }

    Shortcut {
        sequence: StandardKey.Italic
        context: Qt.WindowShortcut
        enabled: editor.activeFocus && italicAction.enabled
        onActivated: control.applyItalic()
    }

    Shortcut {
        sequence: "Ctrl+Shift+X"
        context: Qt.WindowShortcut
        enabled: editor.activeFocus && strikeAction.enabled
        onActivated: control.applyStrikethrough()
    }

    Action {
        id: quoteAction
        text: control.quoteText
        enabled: boldAction.enabled
        onTriggered: control.applyBlockMarker("> ")
    }

    Action {
        id: checklistAction
        text: control.checklistText
        enabled: boldAction.enabled
        onTriggered: control.applyBlockMarker("- [ ] ")
    }

    Rectangle {
        id: formatBubble
        readonly property rect anchorRect: {
            editor.documentLayoutRevision
            const pos = Math.max(0, Math.min(editor.selectionStart, editor.length))
            const rect = editor.positionToRectangle(pos)
            return Qt.rect(rect.x, rect.y - editorViewport.contentY, rect.width, rect.height)
        }
        readonly property bool hasSelection: control.formattedEditing && !control.showingPreview && !control.searchOpen
            && editor.selectedText.length > 0
            && anchorRect.y + anchorRect.height >= 0
            && anchorRect.y <= control.height
        visible: opacity > 0
        enabled: hasSelection
        opacity: hasSelection ? 1 : 0
        scale: hasSelection ? 1 : 0.94
        x: Math.max(6, Math.min(control.width - width - 6, anchorRect.x))
        y: anchorRect.y >= height + 8
            ? anchorRect.y - height - 8
            : Math.min(control.height - height - 6, anchorRect.y + anchorRect.height + 8)
        z: 20
        width: formatActions.implicitWidth + 10
        height: 34
        radius: 9
        color: control.bubbleColor
        border.width: 1
        border.color: control.bubbleBorderColor

        Behavior on opacity { NumberAnimation { duration: 110 } }
        Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

        Row {
            id: formatActions
            anchors.centerIn: parent
            spacing: 1

            ActionIconButton {
                width: 30
                height: 30
                focusPolicy: Qt.NoFocus
                action: boldAction
                glyph: "text-b"
                glyphSize: 15
                glyphColor: control.actionIconColor
                outlineColor: control.actionIconBorder
                usePlasmaIconTheme: control.usePlasmaIconTheme
                tooltipText: control.boldText + " (Ctrl+B)"
                tooltipBg: control.tooltipBg
                tooltipFg: control.tooltipFg
                tooltipBorder: control.bubbleBorderColor
                onPressed: editor.forceActiveFocus()
            }
            ActionIconButton {
                width: 30
                height: 30
                focusPolicy: Qt.NoFocus
                action: italicAction
                glyph: "text-italic"
                glyphSize: 15
                glyphColor: control.actionIconColor
                outlineColor: control.actionIconBorder
                usePlasmaIconTheme: control.usePlasmaIconTheme
                tooltipText: control.italicText + " (Ctrl+I)"
                tooltipBg: control.tooltipBg
                tooltipFg: control.tooltipFg
                tooltipBorder: control.bubbleBorderColor
                onPressed: editor.forceActiveFocus()
            }
            ActionIconButton {
                objectName: "strikethroughButton"
                width: 30
                height: 30
                focusPolicy: Qt.NoFocus
                action: strikeAction
                glyph: "text-strikethrough"
                glyphSize: 15
                glyphColor: control.actionIconColor
                outlineColor: control.actionIconBorder
                usePlasmaIconTheme: control.usePlasmaIconTheme
                Accessible.name: control.strikethroughText
                tooltipText: control.strikethroughText + " (Ctrl+Shift+X)"
                tooltipBg: control.tooltipBg
                tooltipFg: control.tooltipFg
                tooltipBorder: control.bubbleBorderColor
                onPressed: editor.forceActiveFocus()
            }
            Rectangle {
                width: 1
                height: 16
                anchors.verticalCenter: parent.verticalCenter
                color: Qt.rgba(control.inkColor.r, control.inkColor.g, control.inkColor.b, 0.16)
            }
            ActionIconButton {
                width: 30
                height: 30
                focusPolicy: Qt.NoFocus
                action: quoteAction
                glyph: "quotes"
                glyphSize: 15
                glyphColor: control.actionIconColor
                outlineColor: control.actionIconBorder
                usePlasmaIconTheme: control.usePlasmaIconTheme
                tooltipText: control.quoteText
                tooltipBg: control.tooltipBg
                tooltipFg: control.tooltipFg
                tooltipBorder: control.bubbleBorderColor
                onPressed: editor.forceActiveFocus()
            }
            ActionIconButton {
                width: 30
                height: 30
                focusPolicy: Qt.NoFocus
                action: checklistAction
                glyph: "check-square"
                glyphSize: 15
                glyphColor: control.actionIconColor
                outlineColor: control.actionIconBorder
                usePlasmaIconTheme: control.usePlasmaIconTheme
                tooltipText: control.checklistText
                tooltipBg: control.tooltipBg
                tooltipFg: control.tooltipFg
                tooltipBorder: control.bubbleBorderColor
                onPressed: editor.forceActiveFocus()
            }
        }
    }
}
