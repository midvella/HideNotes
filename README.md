# Hide Notes

**A hideable note app pinned to the screen edge for KDE Plasma 6**

**KDE Store** - [HideNotes](https://www.opendesktop.org/p/2383101/)

[English Documentation](../README.md)

---

Hide Notes is a note-taking widget for the KDE Plasma 6 desktop that sits on the left or right edge of your screen. Move your mouse to the edge to reveal your notes, or keep them hidden from view.

## Features

- **Edge notes:** Notes appear as labels along the left or right edge of the screen.
- **Hidden view:** Notes appear when you move your mouse to the edge and hide when you move it away.
- **Automatic saving:** Changes to note titles and content are saved as you type.
- **Markdown and plain text:** Choose how to edit your notes, with support for checklists, quotes, bold, and italic text.
- **Customizable notes:** Choose colors, font sizes, and lined or plain paper.
- **Archive and undo:** Archive notes, restore them when needed, or delete them permanently.
- **Theme options:** Choose between Hide Notes, Adaptive, and Plasma styles.

## System Requirements

- KDE Plasma 6.0 or later
- KDE Frameworks 6
- Qt 6
- Wayland or X11

## Installation

### Automatic installation

```bash
git clone https://github.com/midvella/hidenotes.git
cd hidenotes
chmod +x install.sh
./install.sh
```

### Manual installation

```bash
zip -rq dist/hidenotes.plasmoid metadata.json contents
kpackagetool6 --type Plasma/Applet --install dist/hidenotes.plasmoid
```

To upgrade an existing installation:

```bash
kpackagetool6 --type Plasma/Applet --upgrade dist/hidenotes.plasmoid
```

## Usage

1. Right-click an empty area of your desktop and select **Add Widgets…**. Alternatively, press `Meta+W`.
2. Search for **Hide Notes** and add the widget to your desktop.
3. Place the widget along the left or right edge of your screen.
4. Move your mouse to the edge to reveal your notes. Click a note to edit it.
5. Click `+` to add a note or `X` to close one.

## Settings

Open the settings from the widget’s right-click menu or the **Settings** button on an open note.

- **Font size:** 10–24 px
- **Format:** Markdown or plain text
- **Paper:** Lined or plain
- **Edge:** Left or right
- **Idle visibility:** Hover (Hidden), Dots, or Open
- **Theme:** Hide Notes, Adaptive, or Plasma

[LICENSE](../LICENSE)
