import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

import "js/Translations.js" as Translations
import "js/PaletteHelper.js" as PaletteHelper
import "js/ThemeHelper.js" as ThemeHelper

Item {
    id: appearanceSettings
    implicitWidth: 740
    implicitHeight: 540
    clip: true

    property bool cfg_formattedEditing: true
    property bool cfg_formattedEditingDefault: true
    property string cfg_language: ""
    property string cfg_languageDefault: ""
    property string cfg_notesJson: ""
    property string cfg_fanDirection: "rightToLeft"
    property string cfg_fanDirectionDefault: "rightToLeft"
    property string cfg_stickEdge: "right"
    property string cfg_stickEdgeDefault: "right"
    property bool cfg_showStickTitles: true
    property bool cfg_showStickTitlesDefault: true
    property string cfg_idleDisplayMode: "trafficLight"
    property string cfg_idleDisplayModeDefault: "trafficLight"
    property int cfg_fixedNoteWidth: 640
    property int cfg_fixedNoteWidthDefault: 640
    property int cfg_fixedNoteHeight: 480
    property int cfg_fixedNoteHeightDefault: 480
    property string cfg_paletteJson: ""
    property string cfg_paletteJsonDefault: ""
    property int cfg_noteFontSize: 0
    property int cfg_noteFontSizeDefault: 0
    property string cfg_noteFontFamily: "Noto Sans"
    property string cfg_noteFontFamilyDefault: "Noto Sans"
    property bool cfg_useSystemNoteFont: true
    property bool cfg_useSystemNoteFontDefault: true
    property string cfg_appearanceMode: "adaptive"
    property string cfg_appearanceModeDefault: "adaptive"
    property bool cfg_usePlasmaIconTheme: false
    property bool cfg_usePlasmaIconThemeDefault: false
    property string cfg_archiveRetention: "never"
    property string cfg_archiveRetentionDefault: "never"
    property string title: ""

    readonly property string effectiveLanguage: Translations.effectiveLanguage(cfg_language, Qt.locale().uiLanguages)
    readonly property var paletteEntries: PaletteHelper.fromJson(cfg_paletteJson)
    readonly property var systemDefaultFont: Kirigami.Theme.defaultFont
    readonly property int systemNoteFontSize: ThemeHelper.readableSystemPixelSize(systemDefaultFont.pointSize)
    readonly property int effectiveNoteFontSize: ThemeHelper.notePixelSize(cfg_noteFontSize, systemNoteFontSize)
    readonly property string systemNoteFontFamily: systemDefaultFont.family || "Noto Sans"
    readonly property color settingsIconColour: ThemeHelper.appearanceMode(cfg_appearanceMode) === "hidenotes"
        ? "#667784" : Kirigami.Theme.textColor
    readonly property int settingsIconSize: 16

    function saveConfig() {
        // Plasma passes every configuration key to this page. Preserve the live notes when applying settings.
        cfg_notesJson = Plasmoid.configuration.notesJson
    }

    function text(english, russian) {
        return Translations.text(effectiveLanguage, english, russian)
    }

    function savePalette(entries) {
        cfg_paletteJson = PaletteHelper.toJson(entries)
    }

    function actionIconSource(localPath) {
        return cfg_usePlasmaIconTheme ? "" : Qt.resolvedUrl(localPath)
    }

    function actionIconName(iconName) {
        return cfg_usePlasmaIconTheme ? iconName : ""
    }

    QQC2.ScrollView {
        id: settingsScroll
        anchors.fill: parent
        clip: true
        QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff
        QQC2.ScrollBar.vertical.policy: QQC2.ScrollBar.AsNeeded

        Flickable {
            id: settingsViewport
            objectName: "settingsViewport"
            contentWidth: width
            contentHeight: settingsForm.height + 28
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            clip: true

            Kirigami.FormLayout {
                id: settingsForm
                x: 12
                y: 12
                width: Math.max(0, settingsViewport.width - 28)
                height: implicitHeight

                Kirigami.Separator {
                    Kirigami.FormData.label: appearanceSettings.text("Interface", "Интерфейс")
                    Kirigami.FormData.isSection: true
                }

                LanguageChooser {
                    objectName: "configuredLanguageChooser"
                    Kirigami.FormData.label: appearanceSettings.text("Language:", "Язык:")
                    languageSetting: appearanceSettings.cfg_language
                    onLanguageSelected: function(code) {
                        appearanceSettings.cfg_language = code
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: appearanceSettings.text("Typography", "Типографика")
                    Kirigami.FormData.isSection: true
                }

                QQC2.CheckBox {
                    text: appearanceSettings.text("Markdown preview")
                    checked: cfg_formattedEditing
                    onToggled: cfg_formattedEditing = checked
                }

                QQC2.CheckBox {
                    Kirigami.FormData.label: appearanceSettings.text("Font source:", "Источник:")
                    text: appearanceSettings.text("Use Plasma system font", "Использовать системный шрифт Plasma")
                    checked: cfg_useSystemNoteFont
                    onToggled: cfg_useSystemNoteFont = checked
                }

                RowLayout {
                    Kirigami.FormData.label: appearanceSettings.text("Text size:", "Размер текста:")

                    QQC2.SpinBox {
                        objectName: "notePixelSize"
                        from: 10
                        to: Math.max(24, appearanceSettings.effectiveNoteFontSize)
                        stepSize: 1
                        editable: true
                        value: appearanceSettings.effectiveNoteFontSize
                        Accessible.name: appearanceSettings.text("Text size:", "Размер текста:")
                        onValueModified: cfg_noteFontSize = ThemeHelper.notePixelSize(value, 12)
                    }

                    QQC2.Button {
                        text: appearanceSettings.text("Use system text size")
                        enabled: cfg_noteFontSize !== 0
                        onClicked: cfg_noteFontSize = 0
                    }
                }

                QQC2.Label {
                    visible: cfg_useSystemNoteFont
                    text: appearanceSettings.systemNoteFontFamily + " · " + appearanceSettings.effectiveNoteFontSize + " px"
                    Kirigami.FormData.label: appearanceSettings.text("Current:", "Текущий:")
                    Accessible.description: appearanceSettings.text("System size ", "Системный размер ")
                        + appearanceSettings.systemDefaultFont.pointSize
                        + appearanceSettings.text(" pt is used with a ", " pt используется с минимумом ")
                        + appearanceSettings.systemNoteFontSize
                        + appearanceSettings.text(" px minimum.", " px.")
                }

                Loader {
                    active: !cfg_useSystemNoteFont
                    visible: active
                    Kirigami.FormData.label: appearanceSettings.text("Family:", "Гарнитура:")
                    sourceComponent: Component {
                        QQC2.Button {
                            text: cfg_noteFontFamily
                            icon.source: appearanceSettings.actionIconSource("icons/text-aa.svg")
                            icon.color: appearanceSettings.settingsIconColour
                            icon.width: appearanceSettings.settingsIconSize
                            icon.height: appearanceSettings.settingsIconSize
                            onClicked: {
                                fontPicker.selectedFont = Qt.font({ family: cfg_noteFontFamily, pixelSize: appearanceSettings.effectiveNoteFontSize })
                                fontPicker.open()
                            }
                            Accessible.name: appearanceSettings.text("Choose note typeface", "Выбрать шрифт заметок")

                            HoverHandler {
                                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: appearanceSettings.text("Appearance", "Вид")
                    Kirigami.FormData.isSection: true
                }

                QQC2.ComboBox {
                    Kirigami.FormData.label: appearanceSettings.text("Style:", "Стиль:")
                    model: [
                        { text: "Hide Notes", code: "hidenotes" },
                        { text: appearanceSettings.text("Adaptive", "Адаптивный"), code: "adaptive" },
                        { text: "Plasma", code: "plasma" }
                    ]
                    textRole: "text"
                    currentIndex: {
                        const mode = ThemeHelper.appearanceMode(cfg_appearanceMode)
                        return mode === "hidenotes" ? 0 : (mode === "plasma" ? 2 : 1)
                    }
                    onActivated: cfg_appearanceMode = model[currentIndex].code
                    Accessible.name: appearanceSettings.text("Appearance style", "Стиль оформления")
                }

                QQC2.CheckBox {
                    Kirigami.FormData.label: appearanceSettings.text("Icons:", "Иконки:")
                    text: appearanceSettings.text("Use Plasma icon theme", "Использовать тему иконок Plasma")
                    checked: cfg_usePlasmaIconTheme
                    onToggled: cfg_usePlasmaIconTheme = checked
                    Accessible.description: appearanceSettings.text(
                        "Experimental: replaces bundled Phosphor vectors with the active Plasma icon theme.",
                        "Экспериментально: заменяет локальные Phosphor на иконки активной темы Plasma."
                    )
                }

                QQC2.ComboBox {
                    Kirigami.FormData.label: appearanceSettings.text("Edge:", "Край:")
                    model: [
                        { text: appearanceSettings.text("Right", "Справа"), code: "right" },
                        { text: appearanceSettings.text("Left", "Слева"), code: "left" }
                    ]
                    textRole: "text"
                    currentIndex: cfg_stickEdge === "left" ? 1 : 0
                    onActivated: cfg_stickEdge = model[currentIndex].code
                }

                QQC2.CheckBox {
                    Kirigami.FormData.label: appearanceSettings.text("Sticks:", "Стики:")
                    text: appearanceSettings.text("Show note titles", "Показывать названия заметок")
                    checked: cfg_showStickTitles
                    onToggled: cfg_showStickTitles = checked
                }

                QQC2.ComboBox {
                    Kirigami.FormData.label: appearanceSettings.text("While idle:", "В покое:")
                    model: [
                        { text: appearanceSettings.text("Traffic light", "Светофор"), code: "trafficLight" },
                        { text: appearanceSettings.text("Always show sticks", "Всегда показывать стики"), code: "sticks" },
                        { text: appearanceSettings.text("Hidden until hover", "Скрыть до наведения"), code: "hidden" }
                    ]
                    textRole: "text"
                    currentIndex: cfg_idleDisplayMode === "sticks" ? 1 : cfg_idleDisplayMode === "hidden" ? 2 : 0
                    onActivated: cfg_idleDisplayMode = model[currentIndex].code
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: appearanceSettings.text("Fixed note size", "Фиксированный размер")
                    Kirigami.FormData.isSection: true
                }

                QQC2.SpinBox {
                    from: 420
                    to: 1600
                    stepSize: 20
                    editable: true
                    value: cfg_fixedNoteWidth
                    Kirigami.FormData.label: appearanceSettings.text("Width:", "Ширина:")
                    onValueModified: cfg_fixedNoteWidth = value
                }

                QQC2.SpinBox {
                    from: 300
                    to: 1200
                    stepSize: 20
                    editable: true
                    value: cfg_fixedNoteHeight
                    Kirigami.FormData.label: appearanceSettings.text("Height:", "Высота:")
                    onValueModified: cfg_fixedNoteHeight = value
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: appearanceSettings.text("Archive", "Архив")
                    Kirigami.FormData.isSection: true
                }

                QQC2.ComboBox {
                    Kirigami.FormData.label: appearanceSettings.text("Keep archived notes:", "Хранить заметки:")
                    model: [
                        { text: appearanceSettings.text("Forever", "Всегда"), code: "never" },
                        { text: appearanceSettings.text("30 minutes", "30 минут"), code: "30m" },
                        { text: appearanceSettings.text("1 day", "1 день"), code: "1d" },
                        { text: appearanceSettings.text("7 days", "7 дней"), code: "7d" },
                        { text: appearanceSettings.text("30 days", "30 дней"), code: "30d" }
                    ]
                    textRole: "text"
                    currentIndex: cfg_archiveRetention === "30m" ? 1
                        : cfg_archiveRetention === "1d" ? 2
                        : cfg_archiveRetention === "7d" ? 3
                        : cfg_archiveRetention === "30d" ? 4 : 0
                    onActivated: cfg_archiveRetention = model[currentIndex].code
                }

                Kirigami.Separator {
                    Kirigami.FormData.label: appearanceSettings.text("Colours", "Цвета")
                    Kirigami.FormData.isSection: true
                }

                Column {
                    id: paletteEditor
                    Kirigami.FormData.label: appearanceSettings.text("Palette:", "Палитра:")
                    width: Math.min(360, settingsForm.width - 100)
                    spacing: 8

                    property int selectedIndex: 0
                    readonly property int currentIndex: Math.max(0, Math.min(selectedIndex,
                        Math.max(0, appearanceSettings.paletteEntries.length - 1)))
                    readonly property var currentEntry: appearanceSettings.paletteEntries[currentIndex]

                    QQC2.Label {
                        width: paletteEditor.width
                        text: appearanceSettings.text(
                            "The first colour is the permanent default. Select a swatch to adjust it manually, reorder or remove it.",
                            "Первый цвет — основной. Выберите цвет, чтобы изменить его вручную, переставить или удалить."
                        )
                        wrapMode: Text.WordWrap
                        opacity: 0.72
                    }

                    Flickable {
                        id: paletteStrip
                        width: paletteEditor.width
                        height: 30
                        contentWidth: paletteRow.width
                        contentHeight: height
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        interactive: contentWidth > width
                        QQC2.ScrollBar.horizontal: QQC2.ScrollBar {
                            policy: QQC2.ScrollBar.AsNeeded
                        }

                        Row {
                            id: paletteRow
                            height: paletteStrip.height
                            spacing: 5

                            Repeater {
                                model: appearanceSettings.paletteEntries

                                delegate: QQC2.Button {
                                    required property var modelData
                                    required property int index
                                    width: 24
                                    height: 24
                                    y: 3
                                    padding: 0
                                    checkable: true
                                    checked: paletteEditor.currentIndex === index
                                    hoverEnabled: true
                                    background: Rectangle {
                                        radius: width / 2
                                        color: modelData.paper
                                        border.width: parent.checked ? 2.5 : 1
                                        border.color: parent.checked ? Kirigami.Theme.highlightColor : modelData.ink
                                    }
                                    contentItem: Item { }
                                    onClicked: paletteEditor.selectedIndex = index
                                    Accessible.name: appearanceSettings.text("Select colour ", "Выбрать цвет ") + (index + 1)

                                    HoverHandler {
                                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                        cursorShape: Qt.PointingHandCursor
                                    }
                                }
                            }
                        }
                    }

                    Row {
                        spacing: 6

                        QQC2.Button {
                            text: appearanceSettings.text("Add colour", "Добавить цвет")
                            icon.source: appearanceSettings.actionIconSource("icons/plus-circle.svg")
                            icon.name: appearanceSettings.actionIconName("list-add")
                            icon.color: appearanceSettings.settingsIconColour
                            icon.width: appearanceSettings.settingsIconSize
                            icon.height: appearanceSettings.settingsIconSize
                            onClicked: {
                                let targetHex = settingsInlinePicker.currentHex
                                const alreadyExists = appearanceSettings.paletteEntries.some(function(entry) {
                                    return entry.paper === targetHex
                                })
                                if (alreadyExists) {
                                    const hsv = PaletteHelper.hexToHsv(targetHex)
                                    targetHex = PaletteHelper.hsvToHex(
                                        (hsv.h + 45) % 360,
                                        Math.max(0.35, hsv.s),
                                        Math.max(0.75, hsv.v)
                                    )
                                }
                                const next = PaletteHelper.append(appearanceSettings.paletteEntries, targetHex)
                                appearanceSettings.savePalette(next)
                                for (let i = 0; i < next.length; i += 1) {
                                    if (next[i].paper === targetHex) {
                                        paletteEditor.selectedIndex = i
                                        break
                                    }
                                }
                            }

                            HoverHandler {
                                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                cursorShape: Qt.PointingHandCursor
                            }
                        }

                        QQC2.Button {
                            text: "←"
                            enabled: paletteEditor.currentIndex > 1
                            onClicked: {
                                const movedTo = paletteEditor.currentIndex - 1
                                appearanceSettings.savePalette(PaletteHelper.moveOptional(
                                    appearanceSettings.paletteEntries, paletteEditor.currentIndex, movedTo))
                                paletteEditor.selectedIndex = movedTo
                            }
                            Accessible.name: appearanceSettings.text("Move colour left", "Переместить цвет левее")

                            HoverHandler {
                                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                cursorShape: Qt.PointingHandCursor
                            }
                        }

                        QQC2.Button {
                            text: "→"
                            enabled: paletteEditor.currentIndex > 0
                                && paletteEditor.currentIndex < appearanceSettings.paletteEntries.length - 1
                            onClicked: {
                                const movedTo = paletteEditor.currentIndex + 1
                                appearanceSettings.savePalette(PaletteHelper.moveOptional(
                                    appearanceSettings.paletteEntries, paletteEditor.currentIndex, movedTo))
                                paletteEditor.selectedIndex = movedTo
                            }
                            Accessible.name: appearanceSettings.text("Move colour right", "Переместить цвет правее")

                            HoverHandler {
                                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                cursorShape: Qt.PointingHandCursor
                            }
                        }

                        QQC2.Button {
                            enabled: paletteEditor.currentIndex > 0
                            padding: 6
                            icon.source: appearanceSettings.actionIconSource("icons/trash-simple.svg")
                            icon.name: appearanceSettings.actionIconName("edit-delete")
                            icon.color: appearanceSettings.settingsIconColour
                            icon.width: appearanceSettings.settingsIconSize
                            icon.height: appearanceSettings.settingsIconSize
                            display: QQC2.AbstractButton.IconOnly
                            onClicked: {
                                const deleted = paletteEditor.currentIndex
                                appearanceSettings.savePalette(PaletteHelper.remove(
                                    appearanceSettings.paletteEntries, deleted))
                                paletteEditor.selectedIndex = Math.max(0, deleted - 1)
                            }
                            Accessible.name: appearanceSettings.text("Remove selected colour", "Удалить выбранный цвет")

                            HoverHandler {
                                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                cursorShape: Qt.PointingHandCursor
                            }
                        }

                        QQC2.Button {
                            text: appearanceSettings.text("System picker…", "Выбор цвета…")
                            icon.source: appearanceSettings.actionIconSource("icons/palette.svg")
                            icon.name: appearanceSettings.actionIconName("color-management")
                            icon.color: appearanceSettings.settingsIconColour
                            icon.width: appearanceSettings.settingsIconSize
                            icon.height: appearanceSettings.settingsIconSize
                            onClicked: {
                                palettePicker.editedIndex = paletteEditor.currentIndex
                                palettePicker.selectedColor = paletteEditor.currentEntry.paper
                                palettePicker.open()
                            }

                            HoverHandler {
                                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                cursorShape: Qt.PointingHandCursor
                            }
                        }
                    }

                    Rectangle {
                        width: Math.max(280, Math.min(340, paletteEditor.width))
                        height: settingsInlinePicker.implicitHeight + 24
                        radius: 10
                        color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.04)
                        border.width: 1
                        border.color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.16)

                        InlineColorPicker {
                            id: settingsInlinePicker
                            anchors.fill: parent
                            anchors.margins: 12
                            colorHex: paletteEditor.currentEntry ? paletteEditor.currentEntry.paper : "#fce795"
                            surfaceInk: Kirigami.Theme.textColor
                            surfaceBorder: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.24)
                            systemBackgroundColor: Kirigami.Theme.backgroundColor
                            fontFamily: appearanceSettings.systemNoteFontFamily
                            blackLabel: appearanceSettings.text("Black", "")
                            systemBgLabel: appearanceSettings.text("Use system background", "")
                            showInkSelector: false
                            showPrimaryAction: false
                            showQuickPresets: true

                            onColorEdited: function(hex, resolvedInk) {
                                appearanceSettings.savePalette(PaletteHelper.replace(
                                    appearanceSettings.paletteEntries, paletteEditor.currentIndex, hex))
                            }
                        }
                    }
                }
            }
        }
    }

    ColorDialog {
        id: palettePicker
        property int editedIndex: -1
        title: appearanceSettings.text("Choose colour", "Выберите цвет")
        onAccepted: {
            const chosen = selectedColor.toString()
            const next = editedIndex < 0
                ? PaletteHelper.append(appearanceSettings.paletteEntries, chosen)
                : PaletteHelper.replace(appearanceSettings.paletteEntries, editedIndex, chosen)
            appearanceSettings.savePalette(next)
        }
    }

    FontDialog {
        id: fontPicker
        title: appearanceSettings.text("Choose typeface", "Выберите шрифт")
        onAccepted: {
            cfg_noteFontFamily = selectedFont.family
            cfg_useSystemNoteFont = false
        }
    }
}
