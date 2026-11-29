import QtQuick

import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: Qt.locale().name.indexOf("tr") === 0 ? "Görünüm" : "Appearance"
        icon: "preferences-desktop-color"
        source: "configGeneral.qml"
    }
}
