import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "js/DockLayout.js" as DockLayout

Item {
    id: fanPane

    required property var rootController
    required property Item viewRoot
    required property int tabWidth
    required property int tabHeight
    required property int tabStart
    required property int fanTabPitch
    required property int firstHorizontalTabX
    required property int tabX
    required property int tabY

    anchors.fill: parent
    visible: rootController.selectedId === "" && !rootController.archiveDrawerOpen

    readonly property bool isHoveredOrActive: fanPane.rootController.fanPointerInside
        || fanPane.rootController.compactPointerInside
        || fanPane.rootController.hoveredId !== ""
        || fanPane.rootController.dragActive

    Repeater {
        model: fanPane.rootController.visibleNotes
        delegate: Item {
            id: fanTag
            required property var modelData
            required property int index

            readonly property var noteEntry: fanPane.rootController.noteColour(modelData)
            readonly property var tokens: fanPane.rootController.surfaceTokensForColour(noteEntry)
            readonly property bool isHoveredTag: fanPane.rootController.hoveredId === modelData.id
            readonly property int visualIndex: fanPane.rootController.dragVisualIndex(modelData.id, index)

            readonly property int layoutX: fanPane.rootController.opensRightToLeft
                ? fanPane.viewRoot.width - fanPane.tabWidth - 10
                : 10

            readonly property int layoutY: fanPane.tabStart + visualIndex * fanPane.fanTabPitch

            readonly property real hoverOffset: isHoveredTag
                ? (fanPane.rootController.opensRightToLeft ? -6 : 6)
                : 0

            width: fanPane.tabWidth
            height: fanPane.tabHeight
            x: fanPane.rootController.draggedStickX(modelData.id, layoutX + hoverOffset, width)
            y: fanPane.rootController.draggedStickY(modelData.id, layoutY, height)
            z: fanPane.rootController.dragActive && fanPane.rootController.draggingNoteId === modelData.id
                ? 1000 : DockLayout.stickLayer(visualIndex, false, isHoveredTag)

            Behavior on x {
                enabled: !(fanPane.rootController.dragActive && fanPane.rootController.draggingNoteId === fanTag.modelData.id)
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }
            Behavior on y {
                enabled: !(fanPane.rootController.dragActive && fanPane.rootController.draggingNoteId === fanTag.modelData.id)
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            Rectangle {
                id: tagBackground
                anchors.fill: parent
                radius: 10
                color: fanTag.isHoveredTag
                    ? (fanTag.tokens.isDark ? "#2a323d" : fanTag.tokens.rowHoverTint)
                    : (fanTag.tokens.isDark ? "#181d24" : fanTag.tokens.elevated)
                border.width: fanTag.isHoveredTag ? 1.5 : 1
                border.color: fanTag.isHoveredTag
                    ? (fanTag.tokens.isDark ? "#38bdf8" : fanTag.tokens.spine)
                    : (fanTag.tokens.isDark ? "#475569" : fanTag.tokens.border)
                scale: fanPane.rootController.dragActive && fanPane.rootController.draggingNoteId === modelData.id
                    ? 1.04 : (fanTag.isHoveredTag ? 1.02 : 1)

                Behavior on color { ColorAnimation { duration: 120 } }
                Behavior on scale { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                Behavior on border.color { ColorAnimation { duration: 120 } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 9

                    Rectangle {
                        Layout.preferredWidth: 10
                        Layout.preferredHeight: 10
                        radius: 5
                        color: fanTag.tokens.isDark
                            ? (fanTag.noteEntry.customColor || fanTag.tokens.dash || "#38bdf8")
                            : fanTag.tokens.paper
                        border.width: 1.5
                        border.color: fanTag.tokens.isDark ? "#ffffff" : fanTag.tokens.border
                    }

                    Text {
                        visible: fanPane.rootController.showStickTitles
                        Layout.fillWidth: true
                        textFormat: Text.PlainText
                        text: fanPane.rootController.displayTitle(modelData)
                        color: fanTag.tokens.isDark ? "#f1f5f9" : fanTag.tokens.ink
                        font.family: fanPane.rootController.noteFontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                preventStealing: true
                cursorShape: Qt.PointingHandCursor
                onEntered: fanPane.rootController.hoveredId = fanTag.modelData.id
                onExited: if (fanPane.rootController.hoveredId === fanTag.modelData.id) fanPane.rootController.hoveredId = ""
                onPressed: function(mouse) {
                    const point = mapToItem(fanPane.viewRoot, mouse.x, mouse.y)
                    fanPane.rootController.beginStickDrag(fanTag.modelData.id, point.x, point.y)
                }
                onPositionChanged: function(mouse) {
                    if (pressed) {
                        const point = mapToItem(fanPane.viewRoot, mouse.x, mouse.y)
                        fanPane.rootController.updateStickDrag(
                            point.x,
                            point.y,
                            fanPane.viewRoot.height,
                            fanTag.height,
                            fanPane.tabStart,
                            fanPane.fanTabPitch
                        )
                    }
                }
                onReleased: function() {
                    const wasDragging = fanPane.rootController.dragActive
                    fanPane.rootController.endStickDrag()
                    if (!wasDragging) {
                        fanPane.rootController.openNote(fanTag.modelData.id)
                    }
                }
                onCanceled: fanPane.rootController.cancelStickDrag()
                Accessible.role: Accessible.Button
                Accessible.name: fanPane.rootController.displayTitle(modelData)
            }
        }
    }

    readonly property int actionTagsY: fanPane.tabStart + fanPane.rootController.visibleNotes.length * fanPane.fanTabPitch + 12
    readonly property int actionLayoutX: fanPane.rootController.opensRightToLeft
        ? fanPane.viewRoot.width - fanPane.tabWidth - 10
        : 10

    RowLayout {
        id: actionTagRow
        x: actionLayoutX
        y: Math.max(fanPane.tabStart + 48, Math.min(fanPane.viewRoot.height - 48, actionTagsY))
        width: fanPane.tabWidth
        height: 34
        spacing: 8
        z: 350

        Rectangle {
            id: newNoteTag
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            radius: 8
            color: newNoteMouse.containsMouse
                ? (fanPane.rootController.usesPlasmaAppearance ? Qt.darker(fanPane.rootController.systemBackgroundColour, 1.1) : "#28303a")
                : (fanPane.rootController.usesPlasmaAppearance ? fanPane.rootController.systemBackgroundColour : "#181d24")
            border.width: 1
            border.color: fanPane.rootController.usesPlasmaAppearance ? fanPane.rootController.actionIconBorder : "#475569"

            RowLayout {
                anchors.centerIn: parent
                spacing: 6

                VectorIcon {
                    Layout.preferredWidth: 14
                    Layout.preferredHeight: 14
                    glyph: "plus"
                    color: fanPane.rootController.usesPlasmaAppearance ? fanPane.rootController.systemTextColour : "#e2e8f0"
                    usePlasmaIconTheme: fanPane.rootController.usePlasmaIconTheme
                }

                Text {
                    text: fanPane.rootController.text("New note", "Новая заметка")
                    color: fanPane.rootController.usesPlasmaAppearance ? fanPane.rootController.systemTextColour : "#e2e8f0"
                    font.family: fanPane.rootController.noteFontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }

            MouseArea {
                id: newNoteMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: fanPane.rootController.createNote()
                Accessible.role: Accessible.Button
                Accessible.name: fanPane.rootController.text("New note", "Новая заметка")
            }
        }

        Rectangle {
            id: archiveTag
            Layout.preferredWidth: 38
            Layout.preferredHeight: 34
            radius: 8
            color: archiveMouse.containsMouse
                ? (fanPane.rootController.usesPlasmaAppearance ? Qt.darker(fanPane.rootController.systemBackgroundColour, 1.1) : "#28303a")
                : (fanPane.rootController.usesPlasmaAppearance ? fanPane.rootController.systemBackgroundColour : "#181d24")
            border.width: 1
            border.color: fanPane.rootController.usesPlasmaAppearance ? fanPane.rootController.actionIconBorder : "#475569"

            VectorIcon {
                anchors.centerIn: parent
                width: 15
                height: 15
                glyph: "folder-open"
                color: fanPane.rootController.usesPlasmaAppearance ? fanPane.rootController.systemTextColour : "#e2e8f0"
                usePlasmaIconTheme: fanPane.rootController.usePlasmaIconTheme
            }

            MouseArea {
                id: archiveMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: fanPane.rootController.openArchive()
                Accessible.role: Accessible.Button
                Accessible.name: fanPane.rootController.text("Open archive") + " (" + fanPane.rootController.archivedNotes.length + ")"
            }
        }
    }
}
