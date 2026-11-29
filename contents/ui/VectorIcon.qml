import QtQuick
import QtQuick.Shapes

import org.kde.kirigami as Kirigami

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

    Kirigami.Icon {
        anchors.centerIn: parent
        width: root.width * root.opticalScale
        height: root.height * root.opticalScale
        visible: root.usePlasmaIconTheme && root.plasmaIconName.length > 0
        source: root.plasmaIconName
        color: root.color
    }

    Shape {
        id: vectorShape
        visible: !root.usePlasmaIconTheme || root.plasmaIconName.length === 0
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
