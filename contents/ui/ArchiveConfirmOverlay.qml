import QtQuick

import "js/Translations.js" as Translations

Item {
    id: control

    property bool opened: false
    property string language: "en"
    property color surfaceColor: "#fce795"
    property color cardColor: "#fff4c7"
    property color inkColor: "#392f22"
    property color borderColor: "#c8bf9d"
    property color actionColor: "#667784"
    property color actionBorder: "#d3dce3"
    property color primaryButtonColor: "#3b4956"
    property color primaryButtonTextColor: "#ffffff"
    property bool usePlasmaIconTheme: false
    property string fontFamily: "Noto Sans"

    signal clearRequested()

    function text(english, russian) {
        return Translations.text(language, english, russian)
    }

    anchors.fill: parent
    visible: opacity > 0
    enabled: opened
    opacity: opened ? 1 : 0

    function open() {
        opened = true
    }

    function close() {
        opened = false
    }

    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: Qt.rgba(0.06, 0.08, 0.11, 0.32)

        MouseArea {
            anchors.fill: parent
            onClicked: control.close()
        }
    }

    Rectangle {
        id: confirmationCard
        anchors.centerIn: parent
        width: Math.min(316, parent.width - 32)
        height: 164
        radius: 14
        color: control.cardColor
        border.width: 1
        border.color: control.borderColor
        scale: control.opened ? 1 : 0.96

        Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutBack } }

        MouseArea {
            anchors.fill: parent
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.top: parent.top
            anchors.topMargin: 16
            anchors.right: confirmationCloseButton.left
            anchors.rightMargin: 8
            text: control.text("Clear archive?", "Очистить архив?")
            color: control.inkColor
            font.family: control.fontFamily
            font.pixelSize: 15
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }

        ActionIconButton {
            id: confirmationCloseButton
            anchors.top: parent.top
            anchors.topMargin: 8
            anchors.right: parent.right
            anchors.rightMargin: 8
            width: 28
            height: 28
            focusPolicy: Qt.NoFocus
            onClicked: control.close()
            Accessible.name: control.text("Cancel", "Отмена")
            glyph: "x"
            glyphSize: 16
            glyphColor: control.actionColor
            outlineColor: control.actionBorder
            usePlasmaIconTheme: control.usePlasmaIconTheme
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.top: parent.top
            anchors.topMargin: 52
            wrapMode: Text.Wrap
            text: control.text(
                "All archived notes will be deleted permanently.",
                "Все архивированные заметки будут удалены без возможности восстановления."
            )
            color: control.inkColor
            opacity: 0.72
            font.family: control.fontFamily
            font.pixelSize: 11
            lineHeight: 1.2
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 14
            spacing: 8

            Rectangle {
                width: 80
                height: 32
                radius: 16
                color: cancelArea.containsMouse
                    ? Qt.rgba(control.inkColor.r, control.inkColor.g, control.inkColor.b, 0.12)
                    : "transparent"
                border.width: 1
                border.color: control.actionBorder

                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: control.text("Cancel", "Отмена")
                    color: control.inkColor
                    font.family: control.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: cancelArea
                    objectName: "cancelArchiveAction"
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: control.close()
                }
            }

            Rectangle {
                width: Math.max(116, clearLabel.implicitWidth + 24)
                height: 32
                radius: 16
                color: clearAllArea.containsMouse
                    ? Qt.rgba(control.primaryButtonColor.r, control.primaryButtonColor.g, control.primaryButtonColor.b, 0.86)
                    : control.primaryButtonColor

                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    id: clearLabel
                    anchors.centerIn: parent
                    text: control.text("Clear archive", "Очистить архив")
                    color: control.primaryButtonTextColor
                    font.family: control.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                MouseArea {
                    id: clearAllArea
                    objectName: "clearArchiveAction"
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        control.clearRequested()
                        control.close()
                    }
                }
            }
        }
    }
}
