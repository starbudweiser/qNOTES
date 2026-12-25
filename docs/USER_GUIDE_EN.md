# qNOTES: user guide

Version 1.0.7, macOS 14 or later (Apple Silicon), DESKTOP MAC TOOLKIT.

qNOTES is a rich-text notes app. It is inspired by Tot (The Iconfactory) and not affiliated with its authors.

## Install

1. Download `qNOTES.zip` from the [Releases](https://github.com/starbudweiser/qNOTES/releases) page.
2. Unzip it and move `qNOTES.app` to your Applications folder.
3. Open qNOTES. It shows up in the Dock and in the menu bar.

The language follows your system: English, French, Spanish or Italian.

## The window

![The main window with sample notes](img/fenetre-en.png)

The note list is on the left, with search and the **+** button. The formatting bar and the text are on the right. At the bottom: note count, words, characters and modification date. A note's first line is its title.

## Sorting notes

| Action | How |
| --- | --- |
| New note | ⌘N |
| Find a note | Search field, ⌥⌘F |
| Find in the note | ⌘F |
| Pin | ⇧⌘P or right-click |
| Reorder | drag the note in the list |
| Duplicate, copy text | right-click the note |
| Delete | ⌘⌫ or right-click |

New notes arrive at the top and editing a note does not move it. Dropping a note onto a pinned one pins it. qNOTES asks before deleting a note that has text in it.

## Formatting

| Style | Keys |
| --- | --- |
| Title, subtitle, body | ⌘1, ⌘2, ⌘0 |
| Bold, italic, underline | ⌘B, ⌘I, ⌘U |
| Strikethrough | ⇧⌘X |
| Left, center, right | ⌘{, ⌘\|, ⌘} |
| Bullets, numbers, tasks | ⇧⌘8, ⇧⌘7, ⇧⌘T |
| Link | ⌘K |

The toolbar and the Format menu offer the same styles, with seven colors and "No color". Pasted text takes your font and size.

When you select text, a mini toolbar appears just above it.

![The mini toolbar over a selection](img/mini-en.png)

## Lists and separators

- `-` then space gives the bullet picked in Settings.
- `[]` then space creates a task. Clicking its box checks it and strikes the text.
- Return continues the list. Return on an empty bullet ends it.
- Tab indents the line, Shift-Tab outdents.
- `---` then Return inserts your separator.

## The menu bar panel

![The quick panel](img/volet-en.png)

Click the white dot in the menu bar, or press ⌃⌥N. Each colored dot is a note, in list order. The panel can also create a note, show titles, open the window and be resized from its corner. Esc closes it. Right-click the icon for a menu.

## Widget and Shortcuts

The qNOTES widget comes in three sizes. It shows the first notes of your list, pinned ones first: one, two or up to four. A click opens the note.

The Shortcuts app offers three actions: Create Note, Add Text to Note, Get Note Text.

## Sync and backups

Turn on iCloud Drive sync in Settings, Data tab. Notes go to the `qNOTES` folder of iCloud Drive, one file per note. If a note changes on two Macs, the newest edit wins. Without sync they stay in `~/Library/Application Support/qNOTES`.

While it runs, qNOTES makes one backup a day and keeps the last ten, on your Mac. You can make one on demand. Restoring replaces your current notes after backing them up.

## Import and export

**File > Import Notes…** (⇧⌘I) reads Tot's latest backup without changing Tot, or `.json` (Tot backup), `.md` and `.txt` files. Dates are kept and text you already have is not added twice.

**File > Export as RTF…** (⇧⌘E) saves the open note with its formatting.

## Settings (⌘,)

![Settings, General tab](img/reglages-en.png)

- General: Dock, menu bar or both; panel behavior; numbers in the dots; ⌃⌥N shortcut; translucent background; stay on top; open at login.
- Writing: font or monospaced, size (14, 16, 18 or 20), smart bullets, list bullet, separator.
- Data: iCloud Drive, backups, updates.

## Updates, license

qNOTES updates itself from GitHub releases after checking the signature and notarization.

MIT License, © 2026 Starbudweiser. Provided as is, without warranty. Optional support: [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
