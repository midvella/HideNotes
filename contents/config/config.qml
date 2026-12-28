import QtQuick

import org.kde.plasma.configuration

import "../ui/js/Translations.js" as Translations

ConfigModel {
    ConfigCategory {
        name: Translations.text(Translations.effectiveLanguage("", Qt.locale().uiLanguages), "Appearance and Language")
        icon: "preferences-desktop-locale"
        source: "configGeneral.qml"
    }
}
