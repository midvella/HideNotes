import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "js/PaletteHelper.js" as PaletteHelper

Item {
    id: cardContainer

    required property var rootController
    required property Item viewRoot
    property string systemAppearanceLabel: "Plasma"
    property string storageError: ""
    required property int tabWidth
    required property int tabHeight
    required property int tabStart
    required property int fanTabPitch
    required property int cardWidth
    required property int cardHeight
    required property int cardX
    required property int cardY

    readonly property var selectedNote: rootController.selectedNote
    readonly property var activeEntry: rootController.noteColour(selectedNote)
    readonly property var tokens: rootController.surfaceTokensForColour(activeEntry)

    property bool colorPickerOpen: false
    property bool settingsMenuOpen: false
    readonly property bool formattedMarkdownActive: rootController.formattedEditing

    function setMarkdownPreview(enabled) {
        rootController.updateConfiguration("formattedEditing", enabled)
    }

    function changeNoteFontBy(delta) {
        const size = Math.max(10, Math.min(24, rootController.noteFontSize + delta))
        rootController.updateConfiguration("noteFontSize", size)
    }

    readonly property color highContrastSelectionColor: cardContainer.tokens.isDark
        ? "#0284c7"
        : "#3b82f6"
    readonly property color highContrastSelectedTextColor: "#ffffff"

    readonly property color actionIconNormalColor: cardContainer.tokens.isDark ? "#cbd5e1" : "#475569"
    readonly property color actionIconActiveColor: cardContainer.tokens.isDark ? "#38bdf8" : "#2563eb"
    readonly property color actionIconBorderColor: cardContainer.tokens.isDark ? "#475569" : "#cbd5e1"

    anchors.fill: parent
    visible: rootController.selectedId !== ""

    onVisibleChanged: {
        if (!visible) {
            colorPickerOpen = false
            settingsMenuOpen = false
        }
    }

    function commitPendingTitle() {
        titleEditor.commitTitle()
    }

    Connections {
        target: cardContainer.rootController
        function onFlushPendingEditsRequested() {
            titleEditor.commitTitle()
        }
        function onSelectedIdChanged() {
            cardContainer.colorPickerOpen = false
            cardContainer.settingsMenuOpen = false
        }
    }

    Rectangle {
        id: notePaper
        anchors.fill: parent
        radius: 14
        color: cardContainer.tokens.paper
        border.width: 1
        border.color: cardContainer.tokens.border
        clip: true

        Behavior on color {
            enabled: !cardContainer.colorPickerOpen
            ColorAnimation { duration: 140 }
        }
        Behavior on border.color {
            enabled: !cardContainer.colorPickerOpen
            ColorAnimation { duration: 140 }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Flickable {
                    id: tabsFlickable
                    Layout.fillWidth: true
                    Layout.preferredHeight: 30
                    contentWidth: tabsRow.implicitWidth
                    contentHeight: height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    interactive: contentWidth > width

                    Row {
                        id: tabsRow
                        height: tabsFlickable.height
                        spacing: 6

                        Repeater {
                            model: cardContainer.rootController.visibleNotes
                            delegate: Rectangle {
                                required property var modelData
                                readonly property bool isActive: modelData.id === cardContainer.rootController.selectedId
                                readonly property var tabEntry: cardContainer.rootController.noteColour(modelData)
                                readonly property var tabTokens: cardContainer.rootController.surfaceTokensForColour(tabEntry)

                                height: 28
                                width: Math.max(70, Math.min(160, tabLabel.implicitWidth + 32))
                                radius: 8
                                color: isActive
                                    ? tabTokens.paper
                                    : (tabMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : cardContainer.tokens.rowHoverTint) : (cardContainer.tokens.isDark ? "#1e293b" : Qt.rgba(0, 0, 0, 0.05)))
                                border.width: isActive ? 2 : 1
                                border.color: isActive ? (cardContainer.tokens.isDark ? "#38bdf8" : cardContainer.tokens.ink) : (cardContainer.tokens.isDark ? "#475569" : cardContainer.tokens.border)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    spacing: 6

                                    Rectangle {
                                        Layout.preferredWidth: 8
                                        Layout.preferredHeight: 8
                                        radius: 4
                                        color: tabTokens.isDark ? (tabEntry.customColor || tabTokens.dash || "#38bdf8") : tabTokens.paper
                                        border.width: 1
                                        border.color: tabTokens.isDark ? "#ffffff" : tabTokens.border
                                    }

                                    Text {
                                        id: tabLabel
                                        Layout.fillWidth: true
                                        text: cardContainer.rootController.displayTitle(modelData)
                                        color: isActive ? (cardContainer.tokens.isDark ? "#ffffff" : tabTokens.ink) : (cardContainer.tokens.isDark ? "#cbd5e1" : cardContainer.tokens.ink)
                                        font.family: cardContainer.rootController.noteFontFamily
                                        font.pixelSize: 11
                                        font.weight: isActive ? Font.DemiBold : Font.Normal
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    id: tabMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (modelData.id !== cardContainer.rootController.selectedId) {
                                            cardContainer.rootController.openNote(modelData.id)
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            height: 28
                            width: 28
                            radius: 8
                            color: addTabMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9")
                            border.width: 1
                            border.color: cardContainer.tokens.isDark ? "#475569" : cardContainer.tokens.border

                            VectorIcon {
                                anchors.centerIn: parent
                                width: 12
                                height: 12
                                glyph: "plus"
                                color: cardContainer.actionIconNormalColor
                                usePlasmaIconTheme: cardContainer.rootController.usePlasmaIconTheme
                            }

                            MouseArea {
                                id: addTabMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: cardContainer.rootController.createNote()
                                Accessible.name: cardContainer.rootController.text("New note", "Новая заметка")
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    spacing: 5

                    Rectangle {
                        Layout.preferredHeight: 28
                        Layout.preferredWidth: mdRow.implicitWidth + 14
                        radius: 7
                        color: cardContainer.formattedMarkdownActive
                            ? (cardContainer.tokens.isDark ? Qt.rgba(56/255, 189/255, 248/255, 0.24) : Qt.rgba(37/255, 99/255, 235/255, 0.16))
                            : (mdMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                        border.width: cardContainer.formattedMarkdownActive ? 1.5 : 1
                        border.color: cardContainer.formattedMarkdownActive
                            ? (cardContainer.tokens.isDark ? "#38bdf8" : "#2563eb")
                            : (cardContainer.tokens.isDark ? "#475569" : cardContainer.tokens.border)

                        RowLayout {
                            id: mdRow
                            anchors.centerIn: parent
                            spacing: 4
                            VectorIcon {
                                Layout.preferredWidth: 13
                                Layout.preferredHeight: 13
                                glyph: "text-aa"
                                color: cardContainer.formattedMarkdownActive
                                    ? (cardContainer.tokens.isDark ? "#38bdf8" : "#2563eb")
                                    : (cardContainer.tokens.isDark ? "#94a3b8" : "#64748b")
                            }
                            Text {
                                text: "MD"
                                color: cardContainer.formattedMarkdownActive
                                    ? (cardContainer.tokens.isDark ? "#38bdf8" : "#2563eb")
                                    : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                font.family: cardContainer.rootController.noteFontFamily
                                font.pixelSize: 10
                                font.bold: cardContainer.formattedMarkdownActive
                            }
                        }

                        MouseArea {
                            id: mdMouse
                            objectName: "toggleMarkdownPreview"
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            Accessible.role: Accessible.Button
                            Accessible.name: cardContainer.rootController.text("Markdown preview")
                            onClicked: cardContainer.setMarkdownPreview(!cardContainer.formattedMarkdownActive)
                        }
                    }

                    Rectangle {
                        Layout.preferredHeight: 28
                        Layout.preferredWidth: ruledRow.implicitWidth + 14
                        radius: 7
                        readonly property bool isRuled: cardContainer.selectedNote && cardContainer.selectedNote.ruled === true
                        color: isRuled
                            ? (cardContainer.tokens.isDark ? Qt.rgba(56/255, 189/255, 248/255, 0.24) : Qt.rgba(37/255, 99/255, 235/255, 0.16))
                            : (ruledMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                        border.width: isRuled ? 1.5 : 1
                        border.color: isRuled
                            ? (cardContainer.tokens.isDark ? "#38bdf8" : "#2563eb")
                            : (cardContainer.tokens.isDark ? "#475569" : cardContainer.tokens.border)

                        RowLayout {
                            id: ruledRow
                            anchors.centerIn: parent
                            spacing: 4
                            VectorIcon {
                                Layout.preferredWidth: 12
                                Layout.preferredHeight: 12
                                glyph: "list"
                                color: parent.parent.isRuled
                                    ? (cardContainer.tokens.isDark ? "#38bdf8" : "#2563eb")
                                    : (cardContainer.tokens.isDark ? "#94a3b8" : "#64748b")
                            }
                            Text {
                                text: cardContainer.rootController.text("Ruled", "Çizgili")
                                color: parent.parent.isRuled
                                    ? (cardContainer.tokens.isDark ? "#38bdf8" : "#2563eb")
                                    : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                font.family: cardContainer.rootController.noteFontFamily
                                font.pixelSize: 10
                                font.bold: parent.parent.isRuled
                            }
                        }

                        MouseArea {
                            id: ruledMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (cardContainer.selectedNote) {
                                    cardContainer.rootController.setRuled(cardContainer.rootController.selectedId, !cardContainer.selectedNote.ruled)
                                }
                            }
                        }
                    }

                    ActionIconButton {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        focusPolicy: Qt.NoFocus
                        glyph: "palette"
                        glyphSize: 14
                        glyphColor: cardContainer.colorPickerOpen ? cardContainer.actionIconActiveColor : cardContainer.actionIconNormalColor
                        outlineColor: cardContainer.colorPickerOpen ? cardContainer.actionIconActiveColor : cardContainer.actionIconBorderColor
                        hoverFill: cardContainer.tokens.isDark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
                        usePlasmaIconTheme: cardContainer.rootController.usePlasmaIconTheme
                        tooltipText: cardContainer.rootController.text("Pick custom colour", "Выбрать цвет")
                        tooltipBg: cardContainer.tokens.buttonBg
                        tooltipFg: cardContainer.tokens.buttonFg
                        tooltipBorder: cardContainer.tokens.border
                        tooltipBelow: true
                        onClicked: {
                            cardContainer.settingsMenuOpen = false
                            cardContainer.colorPickerOpen = !cardContainer.colorPickerOpen
                        }
                    }

                    ActionIconButton {
                        objectName: "hideNotesFindButton"
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        glyph: "magnifying-glass"
                        glyphSize: 14
                        glyphColor: editor.searchOpen ? cardContainer.actionIconActiveColor : cardContainer.actionIconNormalColor
                        outlineColor: cardContainer.actionIconBorderColor
                        hoverFill: cardContainer.tokens.isDark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
                        usePlasmaIconTheme: cardContainer.rootController.usePlasmaIconTheme
                        Accessible.name: editor.findText
                        tooltipText: editor.findText + " (Ctrl+F)"
                        tooltipBg: cardContainer.tokens.buttonBg
                        tooltipFg: cardContainer.tokens.buttonFg
                        tooltipBorder: cardContainer.tokens.border
                        tooltipBelow: true
                        onClicked: editor.openSearch()
                    }

                    ActionIconButton {
                        objectName: "noteSettingsToggle"
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        focusPolicy: Qt.NoFocus
                        glyph: "check-square"
                        glyphSize: 14
                        glyphColor: cardContainer.settingsMenuOpen ? cardContainer.actionIconActiveColor : cardContainer.actionIconNormalColor
                        outlineColor: cardContainer.settingsMenuOpen ? cardContainer.actionIconActiveColor : cardContainer.actionIconBorderColor
                        hoverFill: cardContainer.tokens.isDark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
                        usePlasmaIconTheme: cardContainer.rootController.usePlasmaIconTheme
                        tooltipText: cardContainer.rootController.text("Settings", "Настройки")
                        tooltipBg: cardContainer.tokens.buttonBg
                        tooltipFg: cardContainer.tokens.buttonFg
                        tooltipBorder: cardContainer.tokens.border
                        tooltipBelow: true
                        onClicked: {
                            cardContainer.colorPickerOpen = false
                            cardContainer.settingsMenuOpen = !cardContainer.settingsMenuOpen
                        }
                    }

                    ActionIconButton {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        focusPolicy: Qt.NoFocus
                        glyph: "archive"
                        glyphSize: 14
                        glyphColor: cardContainer.actionIconNormalColor
                        outlineColor: cardContainer.actionIconBorderColor
                        hoverFill: cardContainer.tokens.isDark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
                        usePlasmaIconTheme: cardContainer.rootController.usePlasmaIconTheme
                        tooltipText: cardContainer.rootController.text("Archive note", "Архивировать заметку")
                        tooltipBg: cardContainer.tokens.buttonBg
                        tooltipFg: cardContainer.tokens.buttonFg
                        tooltipBorder: cardContainer.tokens.border
                        tooltipBelow: true
                        onClicked: cardContainer.rootController.archiveNote(cardContainer.rootController.selectedId)
                    }

                    ActionIconButton {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        focusPolicy: Qt.NoFocus
                        onClicked: cardContainer.rootController.closeNoteCard()
                        Accessible.name: cardContainer.rootController.text("Collapse note", "Свернуть заметку")
                        tooltipText: Accessible.name
                        tooltipBg: cardContainer.tokens.buttonBg
                        tooltipFg: cardContainer.tokens.buttonFg
                        tooltipBorder: cardContainer.tokens.border
                        tooltipBelow: true
                        glyph: "x"
                        glyphSize: 14
                        glyphColor: cardContainer.actionIconNormalColor
                        outlineColor: cardContainer.actionIconBorderColor
                        hoverFill: cardContainer.tokens.isDark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.08)
                        usePlasmaIconTheme: cardContainer.rootController.usePlasmaIconTheme
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: cardContainer.tokens.border
                opacity: 0.6
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                TextField {
                    id: titleEditor
                    objectName: "hideNotesTitle"
                    Layout.fillWidth: true
                    maximumLength: 72
                    font.bold: true
                    font.pixelSize: cardContainer.rootController.noteFontSize + 4
                    font.family: cardContainer.rootController.noteFontFamily
                    color: cardContainer.tokens.ink
                    placeholderText: cardContainer.rootController.text("Untitled note", "Новая заметка")
                    Accessible.name: cardContainer.rootController.text("Note title")
                    placeholderTextColor: cardContainer.tokens.isDark ? "#64748b" : "#94a3b8"
                    selectByMouse: true
                    selectionColor: cardContainer.highContrastSelectionColor
                    selectedTextColor: cardContainer.highContrastSelectedTextColor
                    background: Rectangle {
                        radius: 6
                        color: titleEditor.activeFocus
                            ? (cardContainer.tokens.isDark ? Qt.rgba(1, 1, 1, 0.05) : Qt.rgba(0, 0, 0, 0.03))
                            : "transparent"
                        border.width: 1
                        border.color: titleEditor.activeFocus ? cardContainer.tokens.buttonFg : cardContainer.tokens.border
                    }

                    property bool loadingTitle: false
                    property bool dirty: false
                    property string loadedNoteId: ""

                    function loadSelectedTitle() {
                        const note = cardContainer.selectedNote
                        const nextId = note ? note.id : ""
                        const nextTitle = note ? String(note.title || "") : ""
                        if (nextId === loadedNoteId && (dirty || text === nextTitle)) {
                            return
                        }
                        loadingTitle = true
                        dirty = false
                        loadedNoteId = nextId
                        text = nextTitle
                        loadingTitle = false
                    }

                    function commitTitle() {
                        if (loadingTitle || loadedNoteId === "" || loadedNoteId !== cardContainer.rootController.selectedId) {
                            return
                        }
                        if (activeFocus && inputMethodComposing) {
                            Qt.inputMethod.commit()
                        }
                        if (!dirty) {
                            return
                        }
                        dirty = false
                        cardContainer.rootController.updateTitle(loadedNoteId, text, false)
                        loadSelectedTitle()
                    }

                    Component.onCompleted: loadSelectedTitle()

                    onTextChanged: {
                        if (!loadingTitle && loadedNoteId !== "" && loadedNoteId === cardContainer.rootController.selectedId) {
                            dirty = true
                            cardContainer.rootController.updateTitle(loadedNoteId, text, true)
                        }
                    }

                    onEditingFinished: commitTitle()
                    onActiveFocusChanged: if (!activeFocus) commitTitle()

                    onAccepted: {
                        commitTitle()
                        editor.focusEditor()
                    }

                    Connections {
                        target: cardContainer
                        function onSelectedNoteChanged() {
                            titleEditor.loadSelectedTitle()
                        }
                    }
                }

                ActionIconButton {
                    objectName: "saveNoteTitle"
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    enabled: titleEditor.dirty
                    opacity: enabled ? 1 : 0.38
                    focusPolicy: Qt.NoFocus
                    glyph: "check"
                    glyphSize: 14
                    glyphColor: cardContainer.tokens.ink
                    outlineColor: cardContainer.tokens.border
                    usePlasmaIconTheme: cardContainer.rootController.usePlasmaIconTheme
                    Accessible.name: cardContainer.rootController.text("Save title")
                    tooltipText: Accessible.name
                    tooltipBg: cardContainer.tokens.buttonBg
                    tooltipFg: cardContainer.tokens.buttonFg
                    tooltipBorder: cardContainer.tokens.border
                    onClicked: titleEditor.commitTitle()
                }

                Label {
                    horizontalAlignment: Text.AlignLeft
                    text: {
                        if (cardContainer.storageError.length > 0) {
                            return cardContainer.rootController.text("Could not save", "Не удалось сохранить")
                        }
                        return cardContainer.rootController.savingPending
                            ? cardContainer.rootController.text("Saving…", "Сохранение…")
                            : cardContainer.rootController.text("Saved", "Сохранено")
                    }
                    color: cardContainer.tokens.ink
                    opacity: cardContainer.storageError.length > 0 ? 0.85 : 0.50
                    font.family: cardContainer.rootController.noteFontFamily
                    font.pixelSize: 10
                }
            }

            NoteEditor {
                id: editor
                objectName: "hideNotesEditor"
                Layout.fillWidth: true
                Layout.fillHeight: true
                formattedEditing: cardContainer.formattedMarkdownActive
                noteId: cardContainer.selectedNote ? cardContainer.selectedNote.id : ""
                markdown: cardContainer.selectedNote ? String(cardContainer.selectedNote.body || "") : ""
                previewEditText: cardContainer.rootController.text("Edit note text")
                paperColor: cardContainer.tokens.paper
                inkColor: cardContainer.tokens.ink
                selectionColor: cardContainer.highContrastSelectionColor
                selectedTextColor: cardContainer.highContrastSelectedTextColor
                ruledLineColor: cardContainer.tokens.isDark ? "#ffffff" : cardContainer.tokens.ruledLine
                ruledLineOpacity: cardContainer.tokens.isDark ? 0.26 : 0.18
                bubbleColor: cardContainer.tokens.elevated
                bubbleBorderColor: cardContainer.tokens.border
                actionIconColor: cardContainer.tokens.ink
                actionIconBorder: cardContainer.tokens.border
                tooltipBg: cardContainer.tokens.buttonBg
                tooltipFg: cardContainer.tokens.buttonFg
                noteFontFamily: cardContainer.rootController.noteFontFamily
                noteFontSize: cardContainer.rootController.noteFontSize
                ruled: cardContainer.selectedNote && cardContainer.selectedNote.ruled === true
                usePlasmaIconTheme: cardContainer.rootController.usePlasmaIconTheme
                placeholderText: cardContainer.rootController.text("Start writing…", "Начните писать…")
                boldText: cardContainer.rootController.text("Bold", "Жирный")
                italicText: cardContainer.rootController.text("Italic", "Курсив")
                strikethroughText: cardContainer.rootController.text("Strikethrough", "Зачёркнутый")
                quoteText: cardContainer.rootController.text("Quote", "Цитата")
                checklistText: cardContainer.rootController.text("Checklist", "Чек-лист")
                toggleTaskPrefix: cardContainer.rootController.text("Toggle task: ", "Переключить задачу: ")
                findText: cardContainer.rootController.text("Find in note")
                previousMatchText: cardContainer.rootController.text("Previous match")
                nextMatchText: cardContainer.rootController.text("Next match")
                closeSearchText: cardContainer.rootController.text("Close search")
                noMatchesText: cardContainer.rootController.text("No matches")
                searchLanguage: cardContainer.rootController.language
                onSearchOpenChanged: if (searchOpen) {
                    cardContainer.colorPickerOpen = false
                    cardContainer.settingsMenuOpen = false
                }
                onMarkdownEdited: function(body, editedNoteId) {
                    cardContainer.rootController.updateBody(editedNoteId, body)
                }
                onChecklistToggled: function(taskIndex, editedNoteId) {
                    cardContainer.rootController.toggleMarkdownChecklist(editedNoteId, taskIndex)
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Flickable {
                    id: paletteBar
                    Layout.preferredWidth: Math.min(paletteDotsRow.implicitWidth, Math.max(96, cardContainer.cardWidth - 240))
                    Layout.preferredHeight: 22
                    contentWidth: paletteDotsRow.implicitWidth
                    contentHeight: height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    interactive: contentWidth > width

                    Row {
                        id: paletteDotsRow
                        height: paletteBar.height
                        spacing: 5

                        Repeater {
                            model: cardContainer.rootController.palette.length
                            delegate: Rectangle {
                                required property int index
                                readonly property var swatchEntry: cardContainer.rootController.colour(index)
                                readonly property bool isCurrentSwatch: cardContainer.selectedNote
                                    && !cardContainer.selectedNote.customColor
                                    && cardContainer.selectedNote.color === index

                                width: 16
                                height: 16
                                anchors.verticalCenter: parent.verticalCenter
                                radius: 8
                                color: swatchEntry.dash
                                border.width: isCurrentSwatch ? 2 : 1
                                border.color: isCurrentSwatch ? cardContainer.tokens.ink : cardContainer.tokens.border

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: cardContainer.rootController.setColor(cardContainer.rootController.selectedId, index)
                                }
                            }
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: {
                        const raw = cardContainer.selectedNote ? String(cardContainer.selectedNote.body || "") : ""
                        const words = raw.trim().length === 0 ? 0 : raw.trim().split(/\s+/).length
                        return words + " " + cardContainer.rootController.text("words", "слов") + " · " + raw.length + " " + cardContainer.rootController.text("chars", "симв.")
                    }
                    color: cardContainer.tokens.ink
                    opacity: 0.48
                    font.family: cardContainer.rootController.noteFontFamily
                    font.pixelSize: 10
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            z: 45
            visible: cardContainer.colorPickerOpen || cardContainer.settingsMenuOpen
            onClicked: {
                cardContainer.colorPickerOpen = false
                cardContainer.settingsMenuOpen = false
            }
        }

        Rectangle {
            id: settingsPopover
            z: 50
            visible: opacity > 0
            enabled: cardContainer.settingsMenuOpen
            opacity: cardContainer.settingsMenuOpen ? 1 : 0
            scale: cardContainer.settingsMenuOpen ? 1 : 0.96
            width: 310
            height: settingsContentLayout.implicitHeight + 28
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.top: parent.top
            anchors.topMargin: 46
            radius: 12
            color: cardContainer.tokens.isDark ? "#181d24" : "#ffffff"
            border.width: 1
            border.color: cardContainer.tokens.isDark ? "#475569" : "#cbd5e1"

            Behavior on opacity { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

            MouseArea {
                anchors.fill: parent
            }

            ColumnLayout {
                id: settingsContentLayout
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: cardContainer.rootController.text("Settings", "Настройки")
                        color: cardContainer.tokens.ink
                        font.family: cardContainer.rootController.noteFontFamily
                        font.pixelSize: 13
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    ActionIconButton {
                        Layout.preferredWidth: 22
                        Layout.preferredHeight: 22
                        glyph: "x"
                        glyphSize: 11
                        glyphColor: cardContainer.tokens.ink
                        outlineColor: cardContainer.tokens.border
                        onClicked: cardContainer.settingsMenuOpen = false
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: cardContainer.tokens.border
                    opacity: 0.5
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: cardContainer.rootController.text("Language:")
                        color: cardContainer.tokens.ink
                        font.family: cardContainer.rootController.noteFontFamily
                        font.pixelSize: 11
                    }
                    Item { Layout.fillWidth: true }
                    LanguageChooser {
                        objectName: "noteLanguageChooser"
                        Layout.maximumWidth: 200
                        languageSetting: cardContainer.rootController.languageSetting ?? ""
                        onLanguageSelected: function(code) {
                            cardContainer.rootController.updateConfiguration("language", code)
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: cardContainer.rootController.text("Text size:", "Размер текста:")
                        color: cardContainer.tokens.ink
                        font.family: cardContainer.rootController.noteFontFamily
                        font.pixelSize: 11
                    }
                    Item { Layout.fillWidth: true }
                    Button {
                        text: "-"
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 26
                        objectName: "decreaseNoteFont"
                        enabled: cardContainer.rootController.noteFontSize > 10
                        onClicked: cardContainer.changeNoteFontBy(-1)
                    }
                    Text {
                        text: cardContainer.rootController.noteFontSize + " px"
                        color: cardContainer.tokens.ink
                        font.family: cardContainer.rootController.noteFontFamily
                        font.pixelSize: 11
                        font.bold: true
                    }
                    Button {
                        text: "+"
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 26
                        objectName: "increaseNoteFont"
                        enabled: cardContainer.rootController.noteFontSize < 24
                        onClicked: cardContainer.changeNoteFontBy(1)
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: cardContainer.rootController.text("Format & Paper:", "Biçim ve Kağıt:")
                        color: cardContainer.tokens.ink
                        font.family: cardContainer.rootController.noteFontFamily
                        font.pixelSize: 11
                        opacity: 0.75
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            radius: 6
                            color: cardContainer.formattedMarkdownActive
                                ? (cardContainer.tokens.isDark ? "#0284c7" : "#2563eb")
                                : (mdBtnMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                            border.width: cardContainer.formattedMarkdownActive ? 1.5 : 1
                            border.color: cardContainer.formattedMarkdownActive ? (cardContainer.tokens.isDark ? "#38bdf8" : "#1d4ed8") : (cardContainer.tokens.isDark ? "#475569" : "#cbd5e1")
                            Text {
                                anchors.centerIn: parent
                                text: cardContainer.rootController.text("Markdown preview")
                                elide: Text.ElideRight
                                width: parent.width - 8
                                horizontalAlignment: Text.AlignHCenter
                                color: cardContainer.formattedMarkdownActive ? "#ffffff" : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                font.family: cardContainer.rootController.noteFontFamily
                                font.pixelSize: 11
                                font.bold: cardContainer.formattedMarkdownActive
                            }
                            MouseArea {
                                id: mdBtnMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: cardContainer.setMarkdownPreview(true)
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            radius: 6
                            color: !cardContainer.formattedMarkdownActive
                                ? (cardContainer.tokens.isDark ? "#0284c7" : "#2563eb")
                                : (ptBtnMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                            border.width: !cardContainer.formattedMarkdownActive ? 1.5 : 1
                            border.color: !cardContainer.formattedMarkdownActive ? (cardContainer.tokens.isDark ? "#38bdf8" : "#1d4ed8") : (cardContainer.tokens.isDark ? "#475569" : "#cbd5e1")
                            Text {
                                anchors.centerIn: parent
                                text: cardContainer.rootController.text("Plain Text", "Düz Metin")
                                color: !cardContainer.formattedMarkdownActive ? "#ffffff" : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                font.family: cardContainer.rootController.noteFontFamily
                                font.pixelSize: 11
                                font.bold: !cardContainer.formattedMarkdownActive
                            }
                            MouseArea {
                                id: ptBtnMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: cardContainer.setMarkdownPreview(false)
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            radius: 6
                            readonly property bool isRuledActive: cardContainer.selectedNote && cardContainer.selectedNote.ruled === true
                            color: isRuledActive
                                ? (cardContainer.tokens.isDark ? "#0284c7" : "#2563eb")
                                : (rlBtnMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                            border.width: isRuledActive ? 1.5 : 1
                            border.color: isRuledActive ? (cardContainer.tokens.isDark ? "#38bdf8" : "#1d4ed8") : (cardContainer.tokens.isDark ? "#475569" : "#cbd5e1")
                            Text {
                                anchors.centerIn: parent
                                text: cardContainer.rootController.text("Ruled", "Çizgili")
                                color: parent.isRuledActive ? "#ffffff" : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                font.family: cardContainer.rootController.noteFontFamily
                                font.pixelSize: 11
                                font.bold: parent.isRuledActive
                            }
                            MouseArea {
                                id: rlBtnMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: if (cardContainer.selectedNote) cardContainer.rootController.setRuled(cardContainer.rootController.selectedId, true)
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            radius: 6
                            readonly property bool isPlainActive: !cardContainer.selectedNote || cardContainer.selectedNote.ruled !== true
                            color: isPlainActive
                                ? (cardContainer.tokens.isDark ? "#0284c7" : "#2563eb")
                                : (plBtnMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                            border.width: isPlainActive ? 1.5 : 1
                            border.color: isPlainActive ? (cardContainer.tokens.isDark ? "#38bdf8" : "#1d4ed8") : (cardContainer.tokens.isDark ? "#475569" : "#cbd5e1")
                            Text {
                                anchors.centerIn: parent
                                text: cardContainer.rootController.text("Plain Paper", "Düz Kağıt")
                                color: parent.isPlainActive ? "#ffffff" : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                font.family: cardContainer.rootController.noteFontFamily
                                font.pixelSize: 11
                                font.bold: parent.isPlainActive
                            }
                            MouseArea {
                                id: plBtnMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: if (cardContainer.selectedNote) cardContainer.rootController.setRuled(cardContainer.rootController.selectedId, false)
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: cardContainer.rootController.text("Dock edge:", "Kenar konumu:")
                        color: cardContainer.tokens.ink
                        font.family: cardContainer.rootController.noteFontFamily
                        font.pixelSize: 11
                        opacity: 0.75
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            radius: 6
                            readonly property bool isRightActive: cardContainer.rootController.stickEdge === "right"
                            color: isRightActive
                                ? (cardContainer.tokens.isDark ? "#0284c7" : "#2563eb")
                                : (rgtBtnMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                            border.width: isRightActive ? 1.5 : 1
                            border.color: isRightActive ? (cardContainer.tokens.isDark ? "#38bdf8" : "#1d4ed8") : (cardContainer.tokens.isDark ? "#475569" : "#cbd5e1")
                            Text {
                                anchors.centerIn: parent
                                text: cardContainer.rootController.text("Right", "Sağ")
                                color: parent.isRightActive ? "#ffffff" : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                font.family: cardContainer.rootController.noteFontFamily
                                font.pixelSize: 11
                                font.bold: parent.isRightActive
                            }
                            MouseArea {
                                id: rgtBtnMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: cardContainer.rootController.updateConfiguration("stickEdge", "right")
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            radius: 6
                            readonly property bool isLeftActive: cardContainer.rootController.stickEdge === "left"
                            color: isLeftActive
                                ? (cardContainer.tokens.isDark ? "#0284c7" : "#2563eb")
                                : (lftBtnMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                            border.width: isLeftActive ? 1.5 : 1
                            border.color: isLeftActive ? (cardContainer.tokens.isDark ? "#38bdf8" : "#1d4ed8") : (cardContainer.tokens.isDark ? "#475569" : "#cbd5e1")
                            Text {
                                anchors.centerIn: parent
                                text: cardContainer.rootController.text("Left", "Sol")
                                color: parent.isLeftActive ? "#ffffff" : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                font.family: cardContainer.rootController.noteFontFamily
                                font.pixelSize: 11
                                font.bold: parent.isLeftActive
                            }
                            MouseArea {
                                id: lftBtnMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: cardContainer.rootController.updateConfiguration("stickEdge", "left")
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: cardContainer.rootController.text("Idle display mode:", "Boştayken görünüm:")
                        color: cardContainer.tokens.ink
                        font.family: cardContainer.rootController.noteFontFamily
                        font.pixelSize: 11
                        opacity: 0.75
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Repeater {
                            model: [
                                { key: "hidden", label: cardContainer.rootController.text("Hidden (Hover)", "Hover (Gizli)") },
                                { key: "trafficLight", label: cardContainer.rootController.text("Dots", "Noktalar") },
                                { key: "sticks", label: cardContainer.rootController.text("Always open", "Açık") }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 28
                                radius: 6
                                readonly property bool isModeActive: cardContainer.rootController.idleDisplayMode === modelData.key
                                color: isModeActive
                                    ? (cardContainer.tokens.isDark ? "#0284c7" : "#2563eb")
                                    : (modeBtnMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                                border.width: isModeActive ? 1.5 : 1
                                border.color: isModeActive ? (cardContainer.tokens.isDark ? "#38bdf8" : "#1d4ed8") : (cardContainer.tokens.isDark ? "#475569" : "#cbd5e1")
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: parent.isModeActive ? "#ffffff" : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                    font.family: cardContainer.rootController.noteFontFamily
                                    font.pixelSize: 10
                                    font.bold: parent.isModeActive
                                }
                                MouseArea {
                                    id: modeBtnMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: cardContainer.rootController.updateConfiguration("idleDisplayMode", modelData.key)
                                }
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    Text {
                        text: cardContainer.rootController.text("Style:", "Tema stili:")
                        color: cardContainer.tokens.ink
                        font.family: cardContainer.rootController.noteFontFamily
                        font.pixelSize: 11
                        opacity: 0.75
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Repeater {
                            model: [
                                { key: "adaptive", label: cardContainer.rootController.text("Adaptive") },
                                { key: "hidenotes", label: "Hide Notes" },
                                { key: "plasma", label: cardContainer.systemAppearanceLabel }
                            ]
                            delegate: Rectangle {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredHeight: 28
                                radius: 6
                                readonly property bool isStyleActive: cardContainer.rootController.appearanceMode === modelData.key
                                color: isStyleActive
                                    ? (cardContainer.tokens.isDark ? "#0284c7" : "#2563eb")
                                    : (styleBtnMouse.containsMouse ? (cardContainer.tokens.isDark ? "#334155" : "#e2e8f0") : (cardContainer.tokens.isDark ? "#1e293b" : "#f1f5f9"))
                                border.width: isStyleActive ? 1.5 : 1
                                border.color: isStyleActive ? (cardContainer.tokens.isDark ? "#38bdf8" : "#1d4ed8") : (cardContainer.tokens.isDark ? "#475569" : "#cbd5e1")
                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    color: parent.isStyleActive ? "#ffffff" : (cardContainer.tokens.isDark ? "#f1f5f9" : "#1e293b")
                                    font.family: cardContainer.rootController.noteFontFamily
                                    font.pixelSize: 10
                                    font.bold: parent.isStyleActive
                                }
                                MouseArea {
                                    id: styleBtnMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: cardContainer.rootController.updateConfiguration("appearanceMode", modelData.key)
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: colorPickerPopover
            z: 50
            visible: opacity > 0
            enabled: cardContainer.colorPickerOpen
            opacity: cardContainer.colorPickerOpen ? 1 : 0
            scale: cardContainer.colorPickerOpen ? 1 : 0.96
            width: 280
            height: inlineCardPicker.implicitHeight + 24
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.top: parent.top
            anchors.topMargin: 46
            radius: 12
            color: cardContainer.tokens.isDark ? "#181d24" : "#ffffff"
            border.width: 1
            border.color: cardContainer.tokens.isDark ? "#475569" : "#cbd5e1"

            Behavior on opacity { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

            MouseArea {
                anchors.fill: parent
            }

            InlineColorPicker {
                id: inlineCardPicker
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                colorHex: cardContainer.tokens.paper
                inkPreference: {
                    if (!cardContainer.selectedNote || !cardContainer.selectedNote.customInk) {
                        return "auto"
                    }
                    return PaletteHelper.relativeLuminance(cardContainer.selectedNote.customInk) > 0.5 ? "light" : "dark"
                }
                surfaceInk: cardContainer.tokens.ink
                surfaceBorder: cardContainer.tokens.border
                systemBackgroundColor: cardContainer.rootController.systemBackgroundColour
                fontFamily: cardContainer.rootController.noteFontFamily
                hexLabel: "HEX"
                inkLabel: cardContainer.rootController.text("Ink:", "")
                autoLabel: cardContainer.rootController.text("Auto", "")
                darkLabel: cardContainer.rootController.text("Dark", "")
                lightLabel: cardContainer.rootController.text("Light", "")
                blackLabel: cardContainer.rootController.text("Black", "")
                systemBgLabel: cardContainer.rootController.text("Use system background", "")
                primaryActionLabel: cardContainer.rootController.text("Add to palette", "")
                showPrimaryAction: true
                showInkSelector: true
                showQuickPresets: true

                onColorEdited: function(hex, resolvedInk) {
                    const inkOverride = inkPreference === "auto" ? null : resolvedInk
                    cardContainer.rootController.setCustomColor(cardContainer.rootController.selectedId, hex, inkOverride)
                }
                onPrimaryActionClicked: function(hex, resolvedInk) {
                    cardContainer.rootController.addCustomColorToPalette(cardContainer.rootController.selectedId, hex)
                    cardContainer.colorPickerOpen = false
                }
            }
        }
    }
}
