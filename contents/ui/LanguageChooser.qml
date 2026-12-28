import QtQuick
import QtQuick.Controls as QQC2

import "js/Translations.js" as Translations

QQC2.ComboBox {
    id: chooser

    property string languageSetting: ""
    readonly property string displayLanguage: Translations.effectiveLanguage(languageSetting, Qt.locale().uiLanguages)

    signal languageSelected(string code)

    model: Translations.languageOptions(displayLanguage)
    textRole: "text"
    valueRole: "code"
    currentIndex: Translations.languageIndex(languageSetting)
    Accessible.name: Translations.text(displayLanguage, "Language")

    onActivated: function(index) {
        chooser.languageSelected(chooser.valueAt(index))
    }
}
