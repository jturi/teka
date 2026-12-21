<div align="center">

<img src="docs/rustcommander-icon.png" width="112" alt="RustCommander icon">

# RustCommander File Manager

**A fast two-pane file manager for Windows.**

An alternative to File Explorer with tabs, folder sizes, archives that open as folders and a built-in photo viewer.<br>
A native app written in Rust. One file, free and open source, no account.

[![Release](https://img.shields.io/github/v/release/jturi/rustcommander?label=release&color=ffb900)](https://github.com/jturi/rustcommander/releases/latest)
[![CI](https://github.com/jturi/rustcommander/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/jturi/rustcommander/actions/workflows/ci.yml)
[![Windows 10 | 11](https://img.shields.io/badge/Windows-10%20%7C%2011-0078d4)](#download)
[![Rust + egui](https://img.shields.io/badge/Rust-egui-b7410e?logo=rust)](#building-from-source)
[![License: MIT](https://img.shields.io/badge/license-MIT-2ea44f)](LICENSE)

### [⬇ Download the installer](https://github.com/jturi/rustcommander/releases/latest/download/RustCommanderSetup.exe) · [Portable version](https://github.com/jturi/rustcommander/releases/latest/download/RustCommander.exe)

[Features](#features-at-a-glance) · [What's new](CHANGELOG.md) · [User guide](DOCS.en.md) · [Plans](ROADMAP.en.md) · [Contributing](CONTRIBUTING.md) · [Українська](README.uk.md)

[![RustCommander video tour](docs/rustcommander-demo.webp)](docs/rustcommander-demo.mp4)

<sub>Video tour: two panes and folder sizes, the photo viewer, archives, copying, tab stacks, themes. [Full-quality MP4](docs/rustcommander-demo.mp4)</sub>

</div>

The interface is available in **English, Ukrainian, Polish, German, Spanish and French**. By default it follows the Windows display language (any other language falls back to English); it can be changed in Settings → Interface → Language and scale.

The portable `RustCommander.exe` keeps its settings in `rustcommander.json` next to it; the installer is `RustCommanderSetup.exe`. The interface is built with [egui](https://github.com/emilk/egui).

![RustCommander: thumbnails in the left pane, details in the right one](docs/rustcommander-en.png)

## Features at a glance
- Two panes with tabs, a folder tree, This PC with drive groups and usage bars.
- Columns: Windows properties, checksums, custom columns with expressions; grouping by any column and manual sorting; thumbnails, tiles, list.
- Search in the bottom panel (AND/OR conditions, a filter library, an optional built-in file index for instant name search), folder synchronization, duplicate finder (MD5, including inside archives).
- Color labels, status icons, collections, batch rename, attributes and dates, links, splitting and joining files.
- An operation queue with its own copy engine (pause, replace dialog with thumbnails), a log with Ctrl+Z undo and CSV export.
- Archives as folders (ZIP, RAR, 7z, TAR — no other programs needed), FTP, SFTP and WebDAV (Nextcloud, NAS; Basic/Digest/NTLM sign-in, files over 4 GB), Google Drive, OneDrive and Dropbox (sign-in in the browser; needs your own client ID).
- A viewer for photos (zoom, rotate, crop, slideshow, several windows), documents (Windows preview handlers), text, Markdown and hex; PSD and TGA thumbnails, external decoders (ImageMagick, ffmpeg…).
- Its own Properties window, the full Windows context menu plus RustCommander items, dark and light themes, remappable keys.
- Scripts: simple `@commands` and the Rhai language, event scripts (startup, entering a folder, selection, tab, new files, finished operation).
- Customizable menus and toolbars: hide, reorder and move built-in menu items, custom buttons, toolbars and menus; several windows (Ctrl+N).
- Windows integration (all optional): replace File Explorer for folders and Win+E, background mode with a tray icon, start with Windows, double-click on the desktop.
- Updates from GitHub Releases.

Menu icons come from [Lucide](https://lucide.dev) (ISC license, see `rustcommander/assets/menuicons/LICENSE`).

**Where to find things: [GUIDE.en.md](GUIDE.en.md).** Full user guide: [DOCS.en.md](DOCS.en.md); plans: [ROADMAP.en.md](ROADMAP.en.md); code map: [STRUCTURE.en.md](STRUCTURE.en.md). Ukrainian originals: [DOCS.md](DOCS.md), [ROADMAP.md](ROADMAP.md), [STRUCTURE.md](STRUCTURE.md).

## In action

**Copying** — 10,000 small files (39 MB) from one SSD to another, RustCommander and Windows Explorer side by side (measured on one PC; the Explorer dialog is in the Windows display language):

![Copying 10,000 small files: RustCommander done in 2.4 s, Windows Explorer in 16.2 s](docs/rustcommander-copy-race-en.webp)

**Two panes** — select photos and drag them into the other pane to copy:

![Selecting three photos and dragging them into the other pane](docs/rustcommander-panes.webp)

**Search** — the search panel looks in the active pane's folder, also inside archives:

![Searching for “png” in a folder and inside a ZIP archive](docs/rustcommander-search.webp)

**Photo viewer** — opens with a double-click, arrows go to the next photo:

![The photo viewer window going through photos](docs/rustcommander-viewer.webp)

## Download
Ready-made files are in **Releases** (built automatically by GitHub Actions for every new version in `main`):
- **`RustCommanderSetup.exe`** — the installer: choose a folder (by default `C:\Program Files\RustCommander`), Start menu and desktop shortcuts, background mode with an icon by the clock; uninstall via Settings → Apps → Installed apps. Without a window: `RustCommanderSetup.exe --install --silent` (`--dir="folder"`, `--desktop`), `RustCommander.exe --uninstall --silent`.
- **`RustCommander.exe`** — the portable version: put the file in any folder and run it.

Requires Windows 10 1903 or later (x64). Release files are built by GitHub Actions from this repository.

## Building from source
1. [Rust](https://rustup.rs) (the **MSVC** toolchain; the version is set by `rustcommander/rust-toolchain.toml`).
2. Visual Studio Build Tools 2022 with the “C++” and “Windows SDK” components.
3. In PowerShell, in the repository root:
   ```powershell
   .\build.ps1
   ```
   The script builds the release, puts `RustCommander.exe` next to it and embeds the icon and version.
   Tests: `cargo test` in the `rustcommander` folder.

To build **and install** in one step, run `.\setup.ps1` in the repository root. It checks the build tools (`-InstallPrerequisites` installs Rust and the Build Tools through winget), builds `RustCommander.exe` and installs it for the current user with a Start menu shortcut. Options: `-Desktop` (desktop shortcut), `-Dir <folder>` (for example `C:\Program Files\RustCommander`, asks for administrator rights), `-Interactive` (installer window), `-Launch`, `-SkipBuild`, `-Uninstall`.

## Translations
The source text in the code is Ukrainian and doubles as the translation key. Translations live in `rustcommander/assets/lang/<code>.txt` as line pairs:
```text
uk: Копіювати
en: Copy
```
Available: `en`, `pl`, `de`, `es`, `fr` (Ukrainian is the source). To add a language, copy `en.txt`, replace `en:` with the language code, translate those lines, add the language to `LANGS` and its Windows language ID to `system_lang` in `rustcommander/src/i18n.rs`. The test `languages_match_english` checks that every language has all lines and the same `{}` placeholders. Corrections of the translations are welcome.

## Code signing policy
Once approved: free code signing provided by [SignPath.io](https://about.signpath.io), certificate by [SignPath Foundation](https://signpath.org).

Release files are not signed yet. We plan to apply to SignPath Foundation again as the project grows.

- Signed files: `RustCommander.exe` and `RustCommanderSetup.exe` from [Releases](https://github.com/jturi/rustcommander/releases). They are built from this repository by [GitHub Actions](.github/workflows/ci.yml); every signing request is approved manually.
- Committers and reviewers: [BaeronGreg](https://github.com/BaeronGreg), [RainbowPlayer](https://github.com/RainbowPlayer)
- Approvers: [BaeronGreg](https://github.com/BaeronGreg)

## Privacy policy
See [PRIVACY.md](PRIVACY.md). In short: RustCommander collects no data about you or your files and has no telemetry. This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it; the only request made without an explicit action is the check for a new version on GitHub, which can be turned off in the installer and in the settings.

## Support
RustCommander is free. If it is useful to you, you can support its development:

[![Buy Me a Coffee](https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png)](https://buymeacoffee.com/baeronsogif)

## License
MIT — see [LICENSE](LICENSE).
