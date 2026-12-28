const assert = require("assert")
const fs = require("fs")
const path = require("path")
const vm = require("vm")

function loadQmlLibrary(relativePath) {
    const fullPath = path.join(__dirname, "..", "contents", "ui", "js", relativePath)
    const raw = fs.readFileSync(fullPath, "utf8").replace(/^\s*\.pragma\s+library\s*/m, "")
    const sandbox = { Math, Date, JSON, Array, Object, String, Number, RegExp, isFinite }
    vm.createContext(sandbox)
    vm.runInContext(raw, sandbox, { filename: fullPath })
    return sandbox
}

const Palette = loadQmlLibrary("PaletteHelper.js")
const Notes = loadQmlLibrary("NoteStore.js")
const Layout = loadQmlLibrary("DockLayout.js")
const Markdown = loadQmlLibrary("MarkdownHelper.js")
const Theme = loadQmlLibrary("ThemeHelper.js")
const I18n = loadQmlLibrary("Translations.js")
const Icons = loadQmlLibrary("IconPaths.js")
const ThemeIcons = loadQmlLibrary("ThemeIconMap.js")

// PaletteHelper tests
const defaultPal = Palette.defaultPalette()
assert.strictEqual(defaultPal.length, 9)
assert.strictEqual(Palette.hexColour("#ABC"), "#aabbcc")
assert.strictEqual(Palette.hexColour("#ff112233"), "#112233")
assert.strictEqual(Palette.parseColourInput("rgb(12, 34, 56)"), "#0c2238")
assert.strictEqual(Palette.parseColourInput("12ab34"), "#12ab34")
assert.strictEqual(Palette.parseColourInput("rgb(300, 0, 0)"), null)

const hsv = Palette.hexToHsv("#2280d6")
const roundTrip = Palette.hsvToHex(hsv.h, hsv.s, hsv.v)
assert.strictEqual(roundTrip.slice(0, 5), "#2280")

// Dark paper (#000000) must yield distinct visible spine/stick/perforation/button contrast
const blackTokens = Palette.surfaceTokens("#000000")
assert.strictEqual(blackTokens.isDark, true)
assert.notStrictEqual(blackTokens.stick, "#000000")
assert.notStrictEqual(blackTokens.spine, "#000000")
assert.notStrictEqual(blackTokens.perforation, "#000000")
assert.ok(Palette.contrastRatio(blackTokens.ink, blackTokens.paper) >= 4.5)
assert.ok(Palette.contrastRatio(blackTokens.buttonFg, blackTokens.buttonBg) >= 4.5)

// Light paper tokens
const yellowTokens = Palette.surfaceTokens("#fce795")
assert.strictEqual(yellowTokens.isDark, false)
assert.ok(Palette.contrastRatio(yellowTokens.ink, yellowTokens.paper) >= 4.5)
assert.ok(Palette.contrastRatio(yellowTokens.buttonFg, yellowTokens.buttonBg) >= 4.5)

// Palette append/replace/remove/reorder
let pal = Palette.append(defaultPal, "#112233")
assert.strictEqual(pal.length, 10)
pal = Palette.replace(pal, 0, "#ffffff")
assert.strictEqual(pal[0].paper, "#ffffff")
pal = Palette.remove(pal, 0) // index 0 protected
assert.strictEqual(pal.length, 10)
pal = Palette.remove(pal, 9)
assert.strictEqual(pal.length, 9)

// NoteStore tests: title live auto-save (allowBlank=true) vs commit (allowBlank=false)
let store = [Notes.welcomeNote("1", "Welcome", "Body")]
store = Notes.withTitle(store, "1", "", "Başlıksız not", true)
assert.strictEqual(store[0].title, "")
store = Notes.withTitle(store, "1", "   ", "Başlıksız not", false)
assert.strictEqual(store[0].title, "Başlıksız not")
store = Notes.withTitle(store, "1", "Alışveriş Listesi", "Başlıksız not", true)
assert.strictEqual(store[0].title, "Alışveriş Listesi")

// Custom per-note colour & palette reset
store = Notes.withCustomColor(store, "1", "#1e293b", "#faf8f5")
assert.strictEqual(store[0].customColor, "#1e293b")
assert.strictEqual(store[0].customInk, "#faf8f5")
store = Notes.withColor(store, "1", 2)
assert.strictEqual(store[0].color, 2)
assert.strictEqual(store[0].customColor, null)

// Archive & restore & retention
const nowIso = "2026-11-29T12:00:00.000Z"
store = Notes.withArchived(store, "1", nowIso)
assert.strictEqual(store[0].archived, true)
assert.strictEqual(store[0].archivedAt, nowIso)
const purged = Notes.withoutExpiredArchived(store, Date.parse("2026-11-29T13:00:00.000Z"), 30 * 60 * 1000)
assert.strictEqual(purged.length, 0)
store = Notes.withRestored(store, "1")
assert.strictEqual(store[0].archived, false)
assert.strictEqual(store[0].archivedAt, null)

// Checklist toggle
store = Notes.withBody(store, "1", "- [ ] First\n- [x] Second")
store = Notes.withToggledMarkdownChecklist(store, "1", 0)
assert.strictEqual(store[0].body, "- [x] First\n- [x] Second")

// DockLayout tests: integer coordinates
const pos = Layout.dialogScreenPosition(
    { x: 0, y: 0, width: 1920, height: 1080 },
    { x: 0, y: 0, width: 1920, height: 1040 },
    { x: 500.5, y: 300.7 },
    641,
    481,
    "right"
)
assert.strictEqual(Number.isInteger(pos.x), true)
assert.strictEqual(Number.isInteger(pos.y), true)
assert.strictEqual(pos.x, 1920 - 641)

// MarkdownHelper tests
assert.strictEqual(Markdown.toggleBlockMarker("one\ntwo", "> "), "> one\n> two")
assert.strictEqual(Markdown.toggleBlockMarker("> one\n> two", "> "), "one\ntwo")
assert.strictEqual(Markdown.toggleBlockMarker("task", "- [ ] "), "- [ ] task")
assert.strictEqual(Markdown.toggleBlockMarker("- [x] task", "- [ ] "), "task")
const dec = Markdown.extractDecorations("- [ ] Buy milk\n> A quote", "Buy milk\nA quote")
assert.strictEqual(dec.checklists.length, 1)
assert.strictEqual(dec.quotes.length, 1)

// ThemeHelper & Translations & Icons tests
assert.strictEqual(Theme.notePixelSize(0, 14), 14)
assert.strictEqual(Theme.notePixelSize(16, 14), 16)
assert.strictEqual(Theme.notePixelSize(30, 14), 24)
assert.strictEqual(Theme.appearanceMode("hidenotes"), "hidenotes")
assert.strictEqual(Theme.appearanceMode("plasma"), "plasma")
assert.strictEqual(I18n.normalize("tr_TR"), "tr")
assert.strictEqual(I18n.effectiveLanguage("", { 0: "nl-NL", 1: "tr-Latn-TR", length: 2 }), "tr")
assert.strictEqual(I18n.effectiveLanguage("en", ["tr_TR"]), "en")
assert.strictEqual(I18n.effectiveLanguage("", ["nl_NL"]), "en")
assert.strictEqual(I18n.languageIndex(""), 0)
assert.strictEqual(I18n.languageOptions("tr")[0].text, "Sistem dili")
assert.strictEqual(I18n.languageOptions("tr")[I18n.languageIndex("tr_TR")].code, "tr")
assert.strictEqual(I18n.text("tr", "Archive note", ""), "Notu arşivle")
assert.strictEqual(I18n.text("tr", "Pick custom colour", ""), "Elle renk seç")
assert.strictEqual(I18n.text("tr", "Settings", "Настройки"), "Ayarlar")
assert.strictEqual(I18n.text("ru", "Ruled", "Çizgili"), "В линейку")
assert.strictEqual(I18n.text("de", "Saved"), "Gespeichert")
assert.ok(Icons.forGlyph("palette").length > 0)
assert.strictEqual(ThemeIcons.forGlyph("palette"), "color-picker")

console.log("All Hide Notes JS helper unit tests passed!")
