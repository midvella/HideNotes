import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.plasma.components as PlasmaComponents

Rectangle {
    id: drawer

    required property var rootController
    readonly property var tokens: rootController.surfaceTokensForColour(rootController.colour(0))

    anchors.fill: parent
    z: 60
    visible: rootController.archiveDrawerOpen && rootController.selectedId === ""
    opacity: visible ? 1 : 0
    scale: visible ? 1 : 0.98
    radius: 14
    color: tokens.paper
    border.width: 1
    border.color: tokens.border

    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

    onVisibleChanged: {
        if (!visible) {
            clearArchiveConfirmation.close()
        }
    }

    MouseArea {
        anchors.fill: parent
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                PlasmaComponents.Label {
                    text: drawer.rootController.text("Archive", "Архив")
                    color: drawer.tokens.ink
                    font.pixelSize: drawer.rootController.noteFontSize + 3
                    font.family: drawer.rootController.noteFontFamily
                    font.bold: true
                }
                PlasmaComponents.Label {
                    text: drawer.rootController.archivedNotes.length === 0
                        ? drawer.rootController.text("No archived notes", "Нет архивированных заметок")
                        : drawer.rootController.archivedNotes.length + " " + drawer.rootController.text("saved here", "сохранено здесь")
                    color: drawer.tokens.ink
                    opacity: 0.62
                    font.family: drawer.rootController.noteFontFamily
                    font.pixelSize: 10
                }
            }

            Rectangle {
                id: clearArchiveButton
                Layout.preferredWidth: Math.max(118, clearArchiveRow.implicitWidth + 24)
                Layout.preferredHeight: 32
                radius: 16
                enabled: drawer.rootController.archivedNotes.length > 0
                opacity: enabled ? 1 : 0.42
                color: clearArchiveArea.containsMouse ? drawer.tokens.rowHoverTint : drawer.tokens.rowTint
                border.width: 1
                border.color: drawer.tokens.border

                Behavior on color { ColorAnimation { duration: 120 } }

                Row {
                    id: clearArchiveRow
                    anchors.centerIn: parent
                    spacing: 5
                    VectorIcon {
                        width: drawer.rootController.iconSizeXs
                        height: drawer.rootController.iconSizeXs
                        glyph: "trash-simple"
                        color: drawer.tokens.ink
                        usePlasmaIconTheme: drawer.rootController.usePlasmaIconTheme
                    }
                    Text {
                        text: drawer.rootController.text("Clear archive", "Очистить архив")
                        color: drawer.tokens.ink
                        font.family: drawer.rootController.noteFontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                }

                MouseArea {
                    id: clearArchiveArea
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: clearArchiveButton.enabled
                    cursorShape: Qt.PointingHandCursor
                    onClicked: clearArchiveConfirmation.open()
                    Accessible.role: Accessible.Button
                    Accessible.name: drawer.rootController.text("Clear archive", "Очистить архив")
                }
            }

            Item {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: drawer.tokens.border
            opacity: 0.75
        }

        ListView {
            id: archiveList
            objectName: "hideNotesArchiveList"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            boundsBehavior: Flickable.StopAtBounds
            model: drawer.visible ? drawer.rootController.archivedNotes : []
            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
                width: 10
            }

            delegate: Rectangle {
                id: archiveRow
                required property var modelData
                readonly property var noteEntry: drawer.rootController.noteColour(modelData)
                readonly property var noteTokens: drawer.rootController.surfaceTokensForColour(noteEntry)

                width: Math.max(0, archiveList.width - (archiveList.ScrollBar.vertical.visible ? 12 : 0))
                height: 58
                radius: 10
                clip: true
                color: rowArea.containsMouse ? drawer.tokens.rowHoverTint : drawer.tokens.rowTint
                border.width: rowArea.containsMouse ? 1 : 0
                border.color: drawer.tokens.border

                Behavior on color { ColorAnimation { duration: 120 } }

                Rectangle {
                    width: 14
                    height: 14
                    radius: 7
                    anchors.left: parent.left
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    color: noteTokens.paper
                    border.width: 1
                    border.color: drawer.tokens.border
                }

                ColumnLayout {
                    anchors.left: parent.left
                    anchors.leftMargin: 36
                    anchors.right: actionButtons.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    Text {
                        Layout.fillWidth: true
                        textFormat: Text.PlainText
                        text: {
                            const t = String(modelData.title || "").trim()
                            return t.length > 0 ? t : drawer.rootController.text("Untitled note", "Новая заметка")
                        }
                        color: drawer.tokens.ink
                        font.family: drawer.rootController.noteFontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        textFormat: Text.PlainText
                        text: drawer.rootController.archiveDateLabel(modelData.archivedAt)
                        color: drawer.tokens.ink
                        opacity: 0.62
                        font.family: drawer.rootController.noteFontFamily
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    id: rowArea
                    anchors.left: parent.left
                    anchors.right: actionButtons.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: drawer.rootController.restoreArchivedNote(modelData.id, true)
                }

                Row {
                    id: actionButtons
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2

                    ActionIconButton {
                        width: 28
                        height: 28
                        focusPolicy: Qt.NoFocus
                        onClicked: drawer.rootController.restoreArchivedNote(modelData.id, true)
                        Accessible.name: drawer.rootController.text("Restore and open", "Восстановить и открыть")
                        tooltipText: Accessible.name
                        tooltipBg: drawer.tokens.buttonBg
                        tooltipFg: drawer.tokens.buttonFg
                        tooltipBorder: drawer.tokens.border
                        tooltipAlignRight: true
                        glyph: "arrow-counter-clockwise"
                        glyphSize: drawer.rootController.iconSizeXs
                        glyphColor: drawer.tokens.ink
                        outlineColor: drawer.tokens.border
                        usePlasmaIconTheme: drawer.rootController.usePlasmaIconTheme
                    }
                    ActionIconButton {
                        width: 28
                        height: 28
                        focusPolicy: Qt.NoFocus
                        onClicked: drawer.rootController.deleteNote(modelData.id)
                        Accessible.name: drawer.rootController.text("Delete permanently", "Удалить навсегда")
                        tooltipText: Accessible.name
                        tooltipBg: drawer.tokens.buttonBg
                        tooltipFg: drawer.tokens.buttonFg
                        tooltipBorder: drawer.tokens.border
                        tooltipAlignRight: true
                        glyph: "trash-simple"
                        glyphSize: drawer.rootController.iconSizeXs
                        glyphColor: drawer.tokens.ink
                        outlineColor: drawer.tokens.border
                        usePlasmaIconTheme: drawer.rootController.usePlasmaIconTheme
                    }
                }
            }

            Item {
                visible: archiveList.count === 0
                width: archiveList.width
                height: Math.max(150, archiveList.height)

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    PlasmaComponents.Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: drawer.rootController.text("Nothing in archive", "Архив пуст")
                        color: drawer.tokens.ink
                        font.family: drawer.rootController.noteFontFamily
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    PlasmaComponents.Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: drawer.rootController.text("Archived notes can be restored here.", "Сюда можно вернуть архивированные заметки.")
                        color: drawer.tokens.ink
                        opacity: 0.62
                        font.family: drawer.rootController.noteFontFamily
                        font.pixelSize: 10
                    }
                }
            }
        }
    }

    ActionIconButton {
        id: closeArchiveButton
        anchors.top: drawer.top
        anchors.topMargin: 8
        anchors.right: drawer.right
        anchors.rightMargin: 8
        width: 32
        height: 32
        z: 80
        focusPolicy: Qt.NoFocus
        onClicked: drawer.rootController.closeArchive()
        Accessible.name: drawer.rootController.text("Close archive", "Закрыть архив")
        tooltipText: Accessible.name
        tooltipBg: drawer.tokens.buttonBg
        tooltipFg: drawer.tokens.buttonFg
        tooltipBorder: drawer.tokens.border
        tooltipBelow: true
        tooltipAlignRight: true
        glyph: "x"
        glyphSize: drawer.rootController.cardActionIconSize
        glyphColor: drawer.tokens.ink
        outlineColor: drawer.tokens.border
        usePlasmaIconTheme: drawer.rootController.usePlasmaIconTheme
    }

    ArchiveConfirmOverlay {
        id: clearArchiveConfirmation
        z: 200
        language: drawer.rootController.language
        surfaceColor: drawer.tokens.paper
        cardColor: drawer.tokens.elevated
        inkColor: drawer.tokens.ink
        borderColor: drawer.tokens.border
        actionColor: drawer.tokens.ink
        actionBorder: drawer.tokens.border
        primaryButtonColor: drawer.tokens.buttonBg
        primaryButtonTextColor: drawer.tokens.buttonFg
        usePlasmaIconTheme: drawer.rootController.usePlasmaIconTheme
        fontFamily: drawer.rootController.noteFontFamily
        onClearRequested: drawer.rootController.clearArchivedNotes()
    }
}
