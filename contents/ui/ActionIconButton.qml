import QtQuick
import QtQuick.Templates as Templates

Templates.ToolButton {
    id: control

    property string glyph: "x"
    property int glyphSize: 16
    property color glyphColor: "#667784"
    property color outlineColor: Qt.rgba(0.18, 0.23, 0.29, 0.18)
    property color hoverFill: "transparent"
    property bool usePlasmaIconTheme: false

    property string tooltipText: ""
    property color tooltipBg: "#2e3640"
    property color tooltipFg: "#f5f7fa"
    property color tooltipBorder: "#566370"
    property bool tooltipBelow: false
    property bool tooltipAlignRight: false

    hoverEnabled: true
    flat: true
    padding: 0
    clip: false
    Accessible.onPressAction: clicked()

    HoverHandler {
        id: pointerCursor
        objectName: "pointerCursor"
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        cursorShape: Qt.PointingHandCursor
    }

    contentItem: Item {
        VectorIcon {
            anchors.centerIn: parent
            width: control.glyphSize
            height: control.glyphSize
            glyph: control.glyph
            color: control.glyphColor
            usePlasmaIconTheme: control.usePlasmaIconTheme
        }
    }

    background: Rectangle {
        radius: Math.min(width, height) / 2
        color: (control.hovered || control.checked || control.activeFocus) ? control.hoverFill : "transparent"
        border.width: (control.hovered || control.checked || control.activeFocus) ? 1 : 0
        border.color: control.outlineColor

        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.width { NumberAnimation { duration: 120 } }
    }

    Rectangle {
        id: inlineTooltip
        visible: opacity > 0 && control.tooltipText.length > 0
        opacity: (control.hovered && control.tooltipText.length > 0) ? 1 : 0
        z: 120
        width: inlineTooltipLabel.implicitWidth + 16
        height: 24
        radius: 7
        color: control.tooltipBg
        border.width: 1
        border.color: control.tooltipBorder
        x: control.tooltipAlignRight
            ? control.width - width
            : Math.round((control.width - width) / 2)
        y: control.tooltipBelow
            ? control.height + 6
            : -height - 6

        Behavior on opacity { NumberAnimation { duration: 110 } }

        Text {
            id: inlineTooltipLabel
            anchors.centerIn: parent
            text: control.tooltipText
            color: control.tooltipFg
            font.pixelSize: 10
            font.weight: Font.Medium
        }
    }
}
