import QtQuick
import QtQuick.Controls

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

    readonly property real taskControlSize: Math.max(14, Math.min(15, Math.round(noteFontSize * 1.2)))

    property alias textEditor: editor
    property alias scrollViewport: editorViewport
    readonly property int taskControlCount: editor.renderedChecklistEntries.length
    readonly property bool bubbleVisible: formatBubble.hasSelection

    signal markdownEdited(string markdown)
    signal checklistToggled(int taskIndex)

    clip: true

    function loadMarkdown(forceReload) {
        if (!forceReload && editor.loadedNoteId === noteId && editor.cachedMarkdown === markdown) {
            return
        }
        const changedNote = editor.loadedNoteId !== noteId
        const previousY = editorViewport.contentY
        const previousCursor = editor.cursorPosition
        editor.loadingStoredText = true
        editor.text = markdown
        editor.loadedNoteId = noteId
        if (!changedNote) {
            editor.cursorPosition = Math.min(previousCursor, editor.length)
        }
        editor.refreshDecorations()
        editor.loadingStoredText = false
        Qt.callLater(function() {
            editorViewport.contentY = changedNote
                ? 0
                : Math.min(previousY, Math.max(0, editorViewport.contentHeight - editorViewport.height))
        })
    }

    function applyBlockMarker(marker) {
        if (editor.selectedText.length === 0) {
            return
        }
        const plainText = editor.getText(0, editor.length)
        const range = MarkdownHelper.visualBlockRange(plainText, editor.selectionStart, editor.selectionEnd)
        const renderedMarkdown = editor.getFormattedText(range.start, range.end)
        const replacement = MarkdownHelper.toggleBlockMarker(renderedMarkdown, marker)
        if (replacement.length === 0) {
            return
        }
        editor.forceActiveFocus()
        editor.remove(range.start, range.end)
        editor.insert(range.start, replacement)
    }

    function applyQuoteOnPress() {
        if (!quoteAction.enabled) {
            return
        }
        quoteAction.appliedOnPress = true
        applyBlockMarker("> ")
    }

    function applyChecklistOnPress() {
        if (!checklistAction.enabled) {
            return
        }
        checklistAction.appliedOnPress = true
        applyBlockMarker("- [ ] ")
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

    function quoteSelection() {
        applyBlockMarker("> ")
    }

    function checklistSelection() {
        applyBlockMarker("- [ ] ")
    }

    function requestChecklistToggle(taskIndex) {
        checklistToggled(taskIndex)
    }

    onNoteIdChanged: loadMarkdown(true)
    onMarkdownChanged: {
        if (!editor.loadingStoredText && editor.cachedMarkdown !== markdown) {
            loadMarkdown(true)
        }
    }
    onFormattedEditingChanged: editor.refreshDecorations()
    onNoteFontSizeChanged: editor.documentLayoutRevision += 1
    onNoteFontFamilyChanged: editor.documentLayoutRevision += 1
    onWidthChanged: editor.documentLayoutRevision += 1
    Component.onCompleted: loadMarkdown(true)

    Item {
        id: ruledPaper
        anchors.fill: parent
        visible: control.ruled
        clip: true

        Repeater {
            model: Math.ceil(ruledPaper.height / 28) + 1
            delegate: Rectangle {
                required property int index
                x: 0
                y: 24 + index * 28 - editorViewport.contentY % 28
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
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick
        ScrollBar.vertical: ScrollBar {
            policy: ScrollBar.AsNeeded
            width: 10
        }

        TextArea.flickable: TextArea {
            id: editor
            z: 1
            textFormat: control.formattedEditing ? TextEdit.MarkdownText : TextEdit.PlainText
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
            property string cachedMarkdown: ""
            property int documentLayoutRevision: 0
            property var renderedChecklistEntries: []
            property var renderedQuoteEntries: []

            function refreshDecorations() {
                const currentText = editor.text
                cachedMarkdown = currentText
                if (!control.formattedEditing) {
                    renderedChecklistEntries = []
                    renderedQuoteEntries = []
                    return currentText
                }
                const decorations = MarkdownHelper.extractDecorations(currentText, getText(0, length))
                renderedChecklistEntries = decorations.checklists
                renderedQuoteEntries = decorations.quotes
                return currentText
            }

            onTextChanged: {
                const exported = refreshDecorations()
                if (!loadingStoredText && loadedNoteId === control.noteId) {
                    control.markdownEdited(exported)
                }
            }
            onContentHeightChanged: documentLayoutRevision += 1
        }
    }

    Item {
        anchors.fill: parent
        clip: true
        z: 4

        Repeater {
            model: editor.renderedQuoteEntries

            delegate: Rectangle {
                required property var modelData
                readonly property rect charRect: {
                    editor.documentLayoutRevision
                    const pos = Math.max(0, Math.min(modelData.position, editor.length))
                    return editor.positionToRectangle(pos)
                }
                x: Math.max(1, charRect.x - 12)
                y: (charRect.y - editorViewport.contentY) + 1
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
        z: 8

        Repeater {
            model: editor.renderedChecklistEntries

            delegate: FocusScope {
                id: taskBlock
                required property var modelData
                objectName: "notionTaskBlock-" + modelData.taskIndex

                readonly property rect charRect: {
                    editor.documentLayoutRevision
                    const pos = Math.max(0, Math.min(taskBlock.modelData.position, editor.length))
                    return editor.positionToRectangle(pos)
                }
                readonly property real textX: charRect.x
                readonly property real textY: charRect.y - editorViewport.contentY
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
        enabled: control.formattedEditing && editor.selectedText.length > 0
        checkable: true
        checked: editor.cursorSelection.font.bold
        onTriggered: {
            editor.cursorSelection.font.bold = checked
            editor.forceActiveFocus()
        }
    }

    Action {
        id: italicAction
        text: control.italicText
        enabled: control.formattedEditing && editor.selectedText.length > 0
        checkable: true
        checked: editor.cursorSelection.font.italic
        onTriggered: {
            editor.cursorSelection.font.italic = checked
            editor.forceActiveFocus()
        }
    }

    Action {
        id: strikeAction
        text: control.strikethroughText
        enabled: control.formattedEditing && editor.selectedText.length > 0
        checkable: true
        checked: editor.cursorSelection.font.strikeout
        onTriggered: {
            editor.cursorSelection.font.strikeout = checked
            editor.forceActiveFocus()
        }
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
        property bool appliedOnPress: false
        text: control.quoteText
        enabled: control.formattedEditing && editor.selectedText.length > 0
        onTriggered: {
            if (!appliedOnPress) {
                control.applyBlockMarker("> ")
            }
            appliedOnPress = false
        }
    }

    Action {
        id: checklistAction
        property bool appliedOnPress: false
        text: control.checklistText
        enabled: control.formattedEditing && editor.selectedText.length > 0
        onTriggered: {
            if (!appliedOnPress) {
                control.applyBlockMarker("- [ ] ")
            }
            appliedOnPress = false
        }
    }

    Rectangle {
        id: formatBubble
        readonly property rect anchorRect: {
            editor.documentLayoutRevision
            const pos = Math.max(0, Math.min(editor.selectionStart, editor.length))
            const rect = editor.positionToRectangle(pos)
            return Qt.rect(rect.x, rect.y - editorViewport.contentY, rect.width, rect.height)
        }
        readonly property bool hasSelection: control.formattedEditing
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
                onPressed: control.applyQuoteOnPress()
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
                onPressed: control.applyChecklistOnPress()
            }
        }
    }
}
