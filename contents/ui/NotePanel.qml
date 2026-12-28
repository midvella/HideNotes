import QtQuick
import QtQuick.Controls

Item {
    id: fullView

    required property var controller
    property real screenHeight: 0
    property real availableWidth: Infinity
    property real availableHeight: Infinity
    property bool scrollsFan: false

    readonly property int tabWidth: 180
    readonly property int tabHeight: 38
    readonly property int tabStart: 36
    readonly property int fanWidth: 210
    readonly property int fanContentHeight: tabStart + (controller.visibleNotes.length + 1) * fanTabPitch + 48
    readonly property int fanHeight: Math.max(380, Math.min(screenHeight > 0 ? screenHeight - 80 : 800, fanContentHeight))
    readonly property int fanTabPitch: 44
    readonly property int firstHorizontalTabX: 0
    readonly property int tabX: controller.opensRightToLeft ? width - tabWidth - 10 : 10
    readonly property int tabY: tabStart
    readonly property int archiveWidth: 400
    readonly property int archiveHeight: 430
    readonly property int cardWidth: Math.min(controller.selectedNoteWidth, availableWidth)
    readonly property int cardHeight: Math.min(controller.selectedNoteHeight, availableHeight)
    readonly property int cardX: 0
    readonly property int cardY: 0
    readonly property bool toastInFan: controller.archiveUndoVisible && !controller.archiveDrawerOpen && controller.selectedId === ""

    implicitWidth: Math.min(availableWidth, controller.archiveDrawerOpen ? archiveWidth
        : (controller.selectedId === ""
            ? (toastInFan ? Math.max(fanWidth, archiveUndoToast.width + 32) : fanWidth)
            : cardWidth))
    implicitHeight: Math.min(availableHeight, controller.archiveDrawerOpen ? archiveHeight
        : (controller.selectedId === ""
            ? fanHeight
            : cardHeight))

    HoverHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onHoveredChanged: controller.fanPointerInside = hovered
    }

    Flickable {
        id: fanViewport
        anchors.fill: parent
        visible: controller.selectedId === "" && !controller.archiveDrawerOpen
        clip: fullView.scrollsFan
        interactive: fullView.scrollsFan && contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: width
        contentHeight: fullView.scrollsFan ? Math.max(height, fullView.fanContentHeight) : height

        ScrollBar.vertical: ScrollBar {
            policy: fanViewport.interactive ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
        }

        Item {
            id: fanSurface
            width: fanViewport.width
            height: fanViewport.contentHeight

            FanDeck {
                rootController: fullView.controller
                viewRoot: fanSurface
                tabWidth: fullView.tabWidth
                tabHeight: fullView.tabHeight
                tabStart: fullView.tabStart
                fanTabPitch: fullView.fanTabPitch
                firstHorizontalTabX: fullView.firstHorizontalTabX
                tabX: fullView.tabX
                tabY: fullView.tabY
            }
        }
    }

    ArchiveDrawer {
        rootController: fullView.controller
    }

    Rectangle {
        id: archiveUndoToast
        visible: fullView.toastInFan
        z: 70
        width: Math.max(136, undoRow.implicitWidth + 24)
        height: 34
        radius: 17
        x: controller.horizontalSticks
            ? Math.round((fullView.width - width) / 2)
            : (controller.opensRightToLeft ? 8 : fullView.width - width - 8)
        y: controller.horizontalSticks
            ? (controller.stickEdge === "top" ? fullView.height - height - 6 : 6)
            : fullView.height - height - 10
        color: controller.usesPlasmaAppearance ? controller.systemBackgroundColour : "#2b2b31"
        border.width: 1
        border.color: controller.usesPlasmaAppearance ? controller.actionIconBorder : "#62626c"
        opacity: visible ? 0.98 : 0

        Behavior on opacity { NumberAnimation { duration: 150 } }

        Row {
            id: undoRow
            anchors.centerIn: parent
            spacing: 8
            Text {
                text: controller.text("Archived", "В архиве")
                color: controller.usesPlasmaAppearance ? controller.systemTextColour : "#f4f3f6"
                font.family: controller.noteFontFamily
                font.pixelSize: 11
            }
            Text {
                text: controller.text("Undo", "Отменить")
                color: controller.usesPlasmaAppearance ? controller.systemHighlightColour : "#fce795"
                font.family: controller.noteFontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: controller.undoArchive()
            Accessible.role: Accessible.Button
            Accessible.name: controller.text("Undo archive", "Отменить архивирование")
        }
    }

    NoteCard {
        rootController: fullView.controller
        viewRoot: fullView
        tabWidth: fullView.tabWidth
        tabHeight: fullView.tabHeight
        tabStart: fullView.tabStart
        fanTabPitch: fullView.fanTabPitch
        cardWidth: fullView.cardWidth
        cardHeight: fullView.cardHeight
        cardX: fullView.cardX
        cardY: fullView.cardY
        systemAppearanceLabel: controller.systemAppearanceLabel
        storageError: controller.storageError
    }
}
