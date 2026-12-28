import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

import "js/DockLayout.js" as DockLayout

PlasmoidItem {
    id: root

    width: 12
    height: 68

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: controller.text("Open archive") + " (" + controller.archivedNotes.length + ")"
            icon.name: "folder-open"
            onTriggered: controller.openArchive()
        }
    ]
    Plasmoid.icon: "note"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.userBackgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    hideOnWindowDeactivate: DockLayout.hidesDialogOnDeactivate(controller.idleDisplayMode)
    toolTipMainText: "Hide Notes"
    toolTipSubText: controller.activeNotes.length + " " + controller.text("notes", "заметок")

    property var dialogAnchor: null
    property bool _aligningDialog: false

    NoteController {
        id: controller
        configuration: Plasmoid.configuration
        systemDefaultFont: Kirigami.Theme.defaultFont
        systemTextColour: Kirigami.Theme.textColor
        systemBackgroundColour: Kirigami.Theme.backgroundColor
        systemHighlightColour: Kirigami.Theme.highlightColor
        systemHighlightedTextColour: Kirigami.Theme.highlightedTextColor

        onPanelActivationRequested: noteDialog.requestActivate()
        onStickEdgeChanged: root.scheduleDialogEdgeAlignment()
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
            screen, usableScreen, anchor, noteDialog.width, noteDialog.height, controller.stickEdge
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

    onAvailableScreenRectChanged: scheduleDialogEdgeAlignment()
    onScreenGeometryChanged: scheduleDialogEdgeAlignment()
    onXChanged: scheduleDialogEdgeAlignment()
    onYChanged: scheduleDialogEdgeAlignment()

    Timer {
        id: dialogEdgeAlignmentTimer
        interval: 16
        repeat: false
        onTriggered: root.alignDialogToScreenEdge()
    }

    compactRepresentation: Item {
        id: compactRoot
        readonly property int compactLength: Math.max(42, Math.min(112, controller.activeNotes.length * 19 + 12))
        implicitWidth: controller.horizontalSticks ? compactLength : 12
        implicitHeight: controller.horizontalSticks ? 12 : compactLength

        Item {
            id: popupAnchor
            width: 1
            height: 1
            x: DockLayout.popupAnchorX(parent.width, controller.stickEdge)
            y: DockLayout.popupAnchorY(parent.height, controller.stickEdge)
            Component.onCompleted: root.dialogAnchor = popupAnchor
            Component.onDestruction: if (root.dialogAnchor === popupAnchor) root.dialogAnchor = null
        }

        Rectangle {
            id: compactStrip
            visible: controller.showTrafficLight
            width: controller.horizontalSticks ? parent.compactLength : 12
            height: controller.horizontalSticks ? 12 : parent.compactLength
            x: DockLayout.compactX(parent.width, width, controller.stickEdge)
            y: DockLayout.compactY(parent.height, height, controller.stickEdge)
            radius: 6
            color: controller.usesPlasmaAppearance ? Qt.darker(controller.systemBackgroundColour, 1.16) : "#1d1d20"
            opacity: noteDialog.visible ? 0 : 0.94
            scale: noteDialog.visible ? 0.92 : 1

            Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }

            Column {
                visible: !controller.horizontalSticks
                anchors.centerIn: parent
                spacing: 5
                Repeater {
                    model: controller.activeNotes.slice(0, 8)
                    delegate: Rectangle {
                        required property var modelData
                        readonly property var tokens: controller.surfaceTokensForColour(controller.noteColour(modelData))
                        width: 7
                        height: 14
                        radius: 3
                        color: tokens.stick
                        Behavior on color { ColorAnimation { duration: 160 } }
                    }
                }
            }

            Row {
                visible: controller.horizontalSticks
                anchors.centerIn: parent
                spacing: 5
                Repeater {
                    model: controller.activeNotes.slice(0, 8)
                    delegate: Rectangle {
                        required property var modelData
                        readonly property var tokens: controller.surfaceTokensForColour(controller.noteColour(modelData))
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
                controller.compactPointerInside = true
                if (!noteDialog.visible) {
                    controller.showNotes()
                }
            }
            onExited: {
                controller.compactPointerInside = false
            }
            onClicked: controller.showNotes()
        }
    }

    Component {
        id: noteView

        NotePanel {
            controller: root.noteController
            screenHeight: root.screenGeometry.height
        }
    }

    readonly property NoteController noteController: controller

    fullRepresentation: noteView

    PlasmaCore.Dialog {
        id: noteDialog
        visualParent: root.dialogAnchor || root
        type: PlasmaCore.Dialog.Dock
        flags: Qt.WindowStaysOnTopHint
        location: controller.stickEdge === "left" ? PlasmaCore.Types.LeftEdge : PlasmaCore.Types.RightEdge
        backgroundHints: PlasmaCore.Dialog.NoBackground
        color: Qt.rgba(0, 0, 0, 0)
        hideOnWindowDeactivate: DockLayout.hidesDialogOnDeactivate(controller.idleDisplayMode)
        visible: controller.panelVisible
        width: mainItem ? mainItem.implicitWidth : 210
        height: mainItem ? mainItem.implicitHeight : 400

        onWidthChanged: root.scheduleDialogEdgeAlignment()
        onHeightChanged: root.scheduleDialogEdgeAlignment()
        onActiveChanged: {
            if (!active) {
                controller.flushPendingEdits()
            }
        }
        onVisibleChanged: {
            if (visible) {
                root.scheduleDialogEdgeAlignment()
            } else {
                controller.panelVisible = false
            }
        }

        mainItem: Item {
            readonly property bool toastInFan: controller.archiveUndoVisible && !controller.archiveDrawerOpen && controller.selectedId === ""
            readonly property int desiredWidth: controller.archiveDrawerOpen ? 400
                : (controller.selectedId === ""
                    ? (toastInFan ? 230 : 210)
                    : Math.max(210, controller.selectedNoteWidth + 30))
            readonly property int desiredHeight: controller.archiveDrawerOpen ? 430
                : (controller.selectedId === ""
                    ? Math.max(380, Math.min(root.screenGeometry.height > 0 ? root.screenGeometry.height - 80 : 800, 36 + (controller.visibleNotes.length + 1) * 44 + 48))
                    : Math.max(controller.fixedNoteHeight, controller.selectedNoteHeight + 30))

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
