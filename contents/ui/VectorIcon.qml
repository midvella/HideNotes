import QtQuick
import QtQuick.Shapes

import "js/IconPaths.js" as IconPaths
import "js/ThemeIconMap.js" as ThemeIconMap

Item {
    id: root

    property string glyph: "archive"
    property color color: "#596978"
    property bool usePlasmaIconTheme: false

    readonly property bool valid: glyphPath.path.length > 0
    readonly property string plasmaIconName: ThemeIconMap.forGlyph(glyph)
    readonly property real opticalScale: glyph === "archive" ? 1.16 : 1.0

    Loader {
        id: themeIcon
        anchors.centerIn: parent
        width: root.width * root.opticalScale
        height: root.height * root.opticalScale
        active: root.usePlasmaIconTheme && root.plasmaIconName.length > 0
        source: active ? Qt.resolvedUrl("PlasmaThemeIcon.qml") : ""
    }

    Binding {
        target: themeIcon.item
        property: "source"
        value: root.plasmaIconName
        when: themeIcon.status === Loader.Ready
    }

    Binding {
        target: themeIcon.item
        property: "color"
        value: root.color
        when: themeIcon.status === Loader.Ready
    }

    Shape {
        id: vectorShape
        visible: themeIcon.status !== Loader.Ready
        width: 256
        height: 256
        x: (root.width - width * scale) / 2
        y: (root.height - height * scale) / 2
        scale: Math.min(root.width / width, root.height / height) * root.opticalScale
        transformOrigin: Item.TopLeft
        asynchronous: false
        antialiasing: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.color
            strokeColor: "transparent"

            PathSvg {
                id: glyphPath
                path: IconPaths.forGlyph(root.glyph)
            }
        }
    }
}
