import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import "js/PaletteHelper.js" as PaletteHelper

Item {
    id: picker

    property string colorHex: "#fce795"
    property string inkPreference: "auto"
    property color surfaceInk: "#201d1a"
    property color surfaceBorder: "#c8c2b6"
    property color systemBackgroundColor: "#ffffff"
    property string fontFamily: "Noto Sans"
    property int compactWidth: 256

    property string hexLabel: "HEX"
    property string inkLabel: "Ink:"
    property string autoLabel: "Auto"
    property string darkLabel: "Dark"
    property string lightLabel: "Light"
    property string blackLabel: "Black"
    property string systemBgLabel: "Use system background"
    property string primaryActionLabel: ""
    property bool showPrimaryAction: false
    property bool showInkSelector: true
    property bool showQuickPresets: true

    signal colorEdited(string hex, string resolvedInk)
    signal primaryActionClicked(string hex, string resolvedInk)

    property real hue: 48
    property real sat: 0.41
    property real val: 0.99
    property bool _syncing: false
    property bool _userInteracting: false

    readonly property string currentHex: PaletteHelper.hsvToHex(hue, sat, val)
    readonly property var currentRgb: PaletteHelper.hexToRgb(currentHex)
    readonly property string resolvedInk: inkPreference === "dark"
        ? "#201d1a"
        : (inkPreference === "light" ? "#faf8f5" : PaletteHelper.inkFor(currentHex))

    implicitWidth: compactWidth
    implicitHeight: layoutColumn.implicitHeight

    function loadHex(hex, preserveHueWhenAchromatic) {
        if (_userInteracting) {
            return
        }
        const normalized = PaletteHelper.hexColour(hex)
        if (!normalized) {
            return
        }
        _syncing = true
        const hsv = PaletteHelper.hexToHsv(normalized)
        if (!preserveHueWhenAchromatic || (hsv.s > 0.01 && hsv.v > 0.01)) {
            hue = hsv.h
        }
        sat = hsv.s
        val = hsv.v
        if (!hexField.activeFocus) {
            hexField.text = normalized.toUpperCase()
        }
        _syncing = false
    }

    function emitCurrentChange() {
        const hex = PaletteHelper.hsvToHex(hue, sat, val)
        if (!hexField.activeFocus) {
            _syncing = true
            hexField.text = hex.toUpperCase()
            _syncing = false
        }
        colorEdited(hex, resolvedInk)
    }

    onColorHexChanged: {
        if (_userInteracting || _syncing) {
            return
        }
        const normalized = PaletteHelper.hexColour(colorHex)
        if (normalized && normalized !== currentHex) {
            loadHex(normalized, true)
        }
    }

    Component.onCompleted: loadHex(colorHex, false)

    ColumnLayout {
        id: layoutColumn
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 8

        Item {
            id: svBox
            Layout.fillWidth: true
            Layout.preferredHeight: 118

            Rectangle {
                anchors.fill: parent
                radius: 8
                color: Qt.hsva(picker.hue / 360, 1, 1, 1)
                clip: true

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: "#ffffffff" }
                        GradientStop { position: 1.0; color: "#00ffffff" }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop { position: 0.0; color: "#00000000" }
                        GradientStop { position: 1.0; color: "#ff000000" }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: "transparent"
                    border.width: 1
                    border.color: picker.surfaceBorder
                }

                Rectangle {
                    id: svThumb
                    width: 14
                    height: 14
                    radius: 7
                    x: Math.max(-7, Math.min(parent.width - 7, picker.sat * parent.width - 7))
                    y: Math.max(-7, Math.min(parent.height - 7, (1 - picker.val) * parent.height - 7))
                    color: picker.currentHex
                    border.width: 2
                    border.color: "#ffffff"

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 1
                        radius: 6
                        color: "transparent"
                        border.width: 1
                        border.color: "#222222"
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                preventStealing: true
                cursorShape: Qt.CrossCursor
                function updateFromPointer(mx, my) {
                    picker.sat = Math.max(0, Math.min(1, mx / width))
                    picker.val = Math.max(0, Math.min(1, 1 - my / height))
                    picker.emitCurrentChange()
                }
                onPressed: function(mouse) {
                    picker._userInteracting = true
                    updateFromPointer(mouse.x, mouse.y)
                }
                onPositionChanged: function(mouse) {
                    if (pressed) {
                        updateFromPointer(mouse.x, mouse.y)
                    }
                }
                onReleased: {
                    picker._userInteracting = false
                }
                onCanceled: {
                    picker._userInteracting = false
                }
            }
        }

        Item {
            id: hueBar
            Layout.fillWidth: true
            Layout.preferredHeight: 16

            Rectangle {
                anchors.fill: parent
                radius: 8
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.000; color: "#ff0000" }
                    GradientStop { position: 0.167; color: "#ffff00" }
                    GradientStop { position: 0.333; color: "#00ff00" }
                    GradientStop { position: 0.500; color: "#00ffff" }
                    GradientStop { position: 0.667; color: "#0000ff" }
                    GradientStop { position: 0.833; color: "#ff00ff" }
                    GradientStop { position: 1.000; color: "#ff0000" }
                }
                border.width: 1
                border.color: picker.surfaceBorder
            }

            Rectangle {
                width: 12
                height: 18
                radius: 6
                y: -1
                x: Math.max(0, Math.min(hueBar.width - width, (picker.hue / 360) * (hueBar.width - width)))
                color: Qt.hsva(picker.hue / 360, 1, 1, 1)
                border.width: 2
                border.color: "#ffffff"
            }

            MouseArea {
                anchors.fill: parent
                preventStealing: true
                cursorShape: Qt.PointingHandCursor
                function updateHue(mx) {
                    const ratio = Math.max(0, Math.min(1, mx / width))
                    picker.hue = Math.min(359.9, ratio * 360)
                    picker.emitCurrentChange()
                }
                onPressed: function(mouse) {
                    picker._userInteracting = true
                    updateHue(mouse.x)
                }
                onPositionChanged: function(mouse) {
                    if (pressed) {
                        updateHue(mouse.x)
                    }
                }
                onReleased: {
                    picker._userInteracting = false
                }
                onCanceled: {
                    picker._userInteracting = false
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 28
                radius: 7
                color: picker.currentHex
                border.width: 1
                border.color: picker.surfaceBorder

                Text {
                    anchors.centerIn: parent
                    text: "Aa"
                    color: picker.resolvedInk
                    font.family: picker.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }

            TextField {
                id: hexField
                Layout.fillWidth: true
                Layout.preferredHeight: 28
                text: picker.currentHex.toUpperCase()
                placeholderText: "#RRGGBB / rgb(r,g,b)"
                color: picker.surfaceInk
                font.family: "monospace"
                font.pixelSize: 11
                selectByMouse: true
                topPadding: 4
                bottomPadding: 4
                leftPadding: 8
                rightPadding: 8
                background: Rectangle {
                    radius: 7
                    color: Qt.rgba(picker.surfaceInk.r, picker.surfaceInk.g, picker.surfaceInk.b, 0.06)
                    border.width: 1
                    border.color: hexField.activeFocus ? picker.surfaceInk : picker.surfaceBorder
                }
                onTextEdited: {
                    if (picker._syncing) {
                        return
                    }
                    const parsed = PaletteHelper.parseColourInput(text)
                    if (parsed) {
                        picker.loadHex(parsed, false)
                        picker.colorEdited(parsed, picker.resolvedInk)
                    }
                }
                onEditingFinished: {
                    text = picker.currentHex.toUpperCase()
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 5

            Repeater {
                model: [
                    { label: "R", value: picker.currentRgb.r, channel: 0 },
                    { label: "G", value: picker.currentRgb.g, channel: 1 },
                    { label: "B", value: picker.currentRgb.b, channel: 2 }
                ]
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 26
                    radius: 6
                    color: Qt.rgba(picker.surfaceInk.r, picker.surfaceInk.g, picker.surfaceInk.b, 0.05)
                    border.width: 1
                    border.color: channelInput.activeFocus ? picker.surfaceInk : picker.surfaceBorder

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 6
                        anchors.rightMargin: 4
                        spacing: 3

                        Text {
                            text: modelData.label
                            color: picker.surfaceInk
                            opacity: 0.65
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }

                        TextInput {
                            id: channelInput
                            Layout.fillWidth: true
                            text: String(modelData.value)
                            color: picker.surfaceInk
                            font.family: "monospace"
                            font.pixelSize: 11
                            horizontalAlignment: Text.AlignRight
                            selectByMouse: true
                            validator: IntValidator { bottom: 0; top: 255 }
                            onTextEdited: {
                                const parsed = parseInt(text, 10)
                                if (isNaN(parsed)) {
                                    return
                                }
                                const clamped = Math.max(0, Math.min(255, parsed))
                                const rgb = picker.currentRgb
                                const r = modelData.channel === 0 ? clamped : rgb.r
                                const g = modelData.channel === 1 ? clamped : rgb.g
                                const b = modelData.channel === 2 ? clamped : rgb.b
                                const hex = PaletteHelper.rgbToHex(r, g, b)
                                picker.loadHex(hex, false)
                                picker.colorEdited(hex, picker.resolvedInk)
                            }
                            onEditingFinished: text = String(modelData.value)
                        }
                    }
                }
            }
        }

        RowLayout {
            visible: picker.showInkSelector
            Layout.fillWidth: true
            spacing: 4

            Text {
                text: picker.inkLabel
                color: picker.surfaceInk
                opacity: 0.72
                font.family: picker.fontFamily
                font.pixelSize: 10
            }

            Repeater {
                model: [
                    { code: "auto", label: picker.autoLabel },
                    { code: "dark", label: picker.darkLabel },
                    { code: "light", label: picker.lightLabel }
                ]
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: 22
                    radius: 6
                    color: picker.inkPreference === modelData.code
                        ? Qt.rgba(picker.surfaceInk.r, picker.surfaceInk.g, picker.surfaceInk.b, 0.16)
                        : "transparent"
                    border.width: 1
                    border.color: picker.inkPreference === modelData.code ? picker.surfaceInk : picker.surfaceBorder

                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: picker.surfaceInk
                        font.family: picker.fontFamily
                        font.pixelSize: 10
                        font.weight: picker.inkPreference === modelData.code ? Font.DemiBold : Font.Normal
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            picker.inkPreference = modelData.code
                            picker.emitCurrentChange()
                        }
                    }
                }
            }
        }

        RowLayout {
            visible: picker.showQuickPresets || picker.showPrimaryAction
            Layout.fillWidth: true
            spacing: 5

            Rectangle {
                visible: picker.showQuickPresets
                Layout.preferredWidth: blackBtnText.implicitWidth + 14
                Layout.preferredHeight: 24
                radius: 6
                color: blackArea.containsMouse
                    ? Qt.rgba(picker.surfaceInk.r, picker.surfaceInk.g, picker.surfaceInk.b, 0.12)
                    : "transparent"
                border.width: 1
                border.color: picker.surfaceBorder

                Text {
                    id: blackBtnText
                    anchors.centerIn: parent
                    text: picker.blackLabel
                    color: picker.surfaceInk
                    font.family: picker.fontFamily
                    font.pixelSize: 10
                }
                MouseArea {
                    id: blackArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        picker.loadHex("#000000", false)
                        picker.colorEdited("#000000", picker.resolvedInk)
                    }
                }
            }

            Rectangle {
                visible: picker.showQuickPresets
                Layout.fillWidth: true
                Layout.preferredHeight: 24
                radius: 6
                color: sysBgArea.containsMouse
                    ? Qt.rgba(picker.surfaceInk.r, picker.surfaceInk.g, picker.surfaceInk.b, 0.12)
                    : "transparent"
                border.width: 1
                border.color: picker.surfaceBorder

                Text {
                    anchors.centerIn: parent
                    width: parent.width - 10
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                    text: picker.systemBgLabel
                    color: picker.surfaceInk
                    font.family: picker.fontFamily
                    font.pixelSize: 10
                }
                MouseArea {
                    id: sysBgArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const sysHex = PaletteHelper.hexColour(picker.systemBackgroundColor.toString()) || "#ffffff"
                        picker.loadHex(sysHex, false)
                        picker.colorEdited(sysHex, picker.resolvedInk)
                    }
                }
            }

            Rectangle {
                visible: picker.showPrimaryAction && picker.primaryActionLabel.length > 0
                Layout.preferredWidth: primaryBtnText.implicitWidth + 16
                Layout.preferredHeight: 24
                radius: 6
                color: primaryArea.containsMouse
                    ? Qt.rgba(picker.surfaceInk.r, picker.surfaceInk.g, picker.surfaceInk.b, 0.24)
                    : Qt.rgba(picker.surfaceInk.r, picker.surfaceInk.g, picker.surfaceInk.b, 0.14)
                border.width: 1
                border.color: picker.surfaceInk

                Text {
                    id: primaryBtnText
                    anchors.centerIn: parent
                    text: picker.primaryActionLabel
                    color: picker.surfaceInk
                    font.family: picker.fontFamily
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    id: primaryArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: picker.primaryActionClicked(picker.currentHex, picker.resolvedInk)
                }
            }
        }
    }
}
