# Hide Notes

**A hideable note app pinned to the screen edge for KDE Plasma 6**

**KDE Store** - [HideNotes](https://www.opendesktop.org/p/2383101/)

[Türkçe belge](docs/README_TR.md)

Stable release **1.0.2**

---

Hide Notes is a note-taking widget for the KDE Plasma 6 desktop that sits on the left or right edge of your screen. Move your mouse to the edge to reveal your notes, or keep them hidden from view.

## What’s new in 1.0.2

- **Search the open note** with `Ctrl+F` or the search icon. The counter shows your position in the results, and the editor scrolls to each match.
- Search controls are available in all 11 supported languages. When the interface is in Turkish, search matches `i` with `İ` and `ı` with `I`.
- Dragging edge tabs to reorder notes is more reliable. Turning off **Show note titles** now hides titles on the tabs.
- You can now activate toolbar buttons with assistive technology. Built-in icons remain visible while Plasma theme icons load.

## Features

- **Edge notes:** Notes appear as labels along the left or right edge of the screen.
- **Hidden view:** Notes appear when you move your mouse to the edge and hide when you move it away.
- **Automatic saving:** Changes to note titles and content are saved as you type.
- **Markdown and plain text:** Choose how to edit your notes, with support for checklists, quotes, bold, and italic text.
- **Markdown preview** preserves the original text when you switch modes. Check or uncheck tasks directly in the preview.
- **Word and character counts** update as you type.
- **Customizable notes:** Choose colors, font sizes, and lined or plain paper.
- **Archive and undo:** Archive notes, restore them when needed, or delete them permanently.
- **Theme options:** Choose between Hide Notes, Adaptive, and Plasma styles.

## System Requirements

- KDE Plasma 6.0 or later
- KDE Frameworks 6
- Qt 6
- Wayland or X11
- Python 3 for building the packages from source

## Installation

### Automatic installation from source

```bash
git clone https://github.com/midvella/HideNotes.git HideNotes
cd HideNotes
chmod +x install.sh
./install.sh
```

If you already have the source, run `./install.sh` from the updated project directory. The installer upgrades existing widgets in place, including older Hide Notes and NoteDeck package IDs installed for your user. Keep your existing widget on the desktop to retain its notes and settings. If Plasma still shows the previous version, sign out and sign back in.

### Manual installation

Download the `.plasmoid` file from the [KDE Store](https://www.opendesktop.org/p/2383101/). Open a terminal in the download folder. If the filename differs from the examples below, use the name of your file.

**New installation**

```bash
kpackagetool6 --type Plasma/Applet --install hidenotes-v1.0.2.plasmoid
```

**Upgrade an existing installation**

```bash
kpackagetool6 --type Plasma/Applet --upgrade hidenotes-v1.0.2.plasmoid
```

### Build the release files

Build both packages from the project root.

```bash
python3 package.py
```

The build creates `dist/hidenotes.plasmoid` for KDE Plasma and `hidenotes.zip` with the project sources. To install or upgrade from your local build, use `dist/hidenotes.plasmoid` in the manual installation commands above.

The four [store screenshots](docs/store/) are 1920 × 1080 PNGs.

## Usage

1. Right-click an empty area of your desktop and select **Add Widgets…**. Alternatively, press `Meta+W`.
2. Search for **Hide Notes** and add the widget to your desktop.
3. Place the widget along the left or right edge of your screen.
4. Move your mouse to the edge to reveal your notes. Click a note to edit it.
5. Click `+` to add a note or `X` to close one.
6. Click the title to rename a note. Press `Enter` to confirm and start editing the body, or click the checkmark to save the title.
7. Drag a tab along the screen edge to reorder your notes.

### Edit and preview Markdown

Click **MD** to switch between Markdown preview and plain text. In Markdown mode, click the note body to edit its source. Select text to open the formatting toolbar. Press `Esc` or click away to see the formatted result.

Plain text mode always shows the source. Pasted URLs remain as written. To create a link, use Markdown such as `[KDE](https://kde.org)`.

### Keyboard shortcuts

| Action | Shortcut |
| --- | --- |
| Search the open note | `Ctrl+F` |
| Next match | `Enter` or `F3` |
| Previous match | `Shift+Enter` or `Shift+F3` |
| Close search or return to Markdown preview | `Esc` |
| Toggle bold on selected text | `Ctrl+B` |
| Toggle italics on selected text | `Ctrl+I` |
| Toggle strikethrough on selected text | `Ctrl+Shift+X` |

## Settings

Open the settings from the widget’s right-click menu or the **Settings** button on an open note.

- **Language:** Follow the system language or choose English, Turkish, Russian, Spanish, Indonesian, German, French, Portuguese, Chinese, Japanese, or Hindi.
- **Font size:** 10–24 px
- **Format:** Markdown or plain text
- **Paper:** Lined or plain
- **Edge:** Left or right
- **Idle visibility:** Hover (Hidden), Dots, or Open
- **Theme:** Hide Notes, Adaptive, or Plasma

Use the `−` and `+` buttons in an open note’s settings to adjust the text size. For more options, open the widget’s settings from its right-click menu.

- Choose the **Plasma system font** or a custom font. Set the size independently or select **Use system text size**.
- Set a **fixed width and height** for all notes and choose whether to **show note titles** on edge tabs.
- Customize the **color palette** with HEX or RGB values and choose automatic, dark, or light text.
- Enable **Use Plasma icon theme** to use your desktop icons (experimental).
- Keep **archived notes** forever by default, or automatically delete them after 30 minutes, 1 day, 7 days, or 30 days.

[LICENSE](LICENSE)
