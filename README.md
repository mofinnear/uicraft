# UICraft — Kawaii UI & App Icon Studio for ArtCraft & macOS

[![Platform](https://img.shields.io/badge/platform-macOS%2013%2B%20(Universal)-black.svg)](#installation)
[![License: AEL-1.0](https://img.shields.io/badge/License-AEL--1.0-2ea44f)](LICENSE)

**UICraft** is a lightweight, native SwiftUI + AppKit desktop utility designed to beautify the **ArtCraft App Suite** (`CADCraft`, `MaterialCraft`, `PhotoCraft`, `SoundCraft`, `TextureCraft`, `ArtCraft Launcher`) with adorable, crisp macOS squircle icon packs—and effortlessly extend the same non-destructive beautification workflow to **any macOS app** on your machine.

---

## ✨ Features

- **5 Built-in Kawaii Icon Packs** (35 crisp 1024×1024 squircle icons + macOS `.icns`):
  - **Minimalist Flat Kawaii (`flat-kawaii`)** ★ Default — clean flat geometric style that scales sharply from 16px to 1024px
  - **3D Soft Clay Blind-Box (`clay-3d`)** — Pixar-like vinyl clay mascots
  - **Kawaii Flat Cat Family (`flat-cats`)** — cohesive healing cat mascot suite
  - **Plush & Jelly Glass (`plush-jelly`)** — translucent frosted candy glass + plush charm
  - **Kawaii Pixel Tools (`pixel-tools`)** — neo-retro cute anthropomorphic creative tools
- **Non-Destructive macOS Icon Engine**:
  - Uses native `NSWorkspace.shared.setIcon` — **never modifies `.app/Contents/`**, preserving original code signatures and enabling **1-click restore**.
  - Simultaneously syncs `ArtCraft Launcher`'s native `app-icon-overrides/` directory.
- **Promote to Any macOS App**:
  - Automatically scans `/Applications`, `/Applications/Utilities`, and `~/Applications`.
  - Drop in any PNG/JPG/WebP/ICNS to render exact-pixel macOS squircle icons with optional gradient backdrops.
- **ArtCraft Launcher Appearance Tweaker**:
  - Visually customize `ArtCraft Launcher` card roundness (`card_shape_pct`), breathing spacing (`spacing_pct`), and hover color highlights (`card_colour_hover`) with automatic `app.ron.bak` backup.
- **Dual GUI + CLI Mode**: Automate icon pack switching from terminal scripts or dotfiles.

---

## 📦 Installation

### Download from GitHub Releases
1. Download `uicraft-<version>-macos-universal.dmg` from [Releases](https://github.com/mofinnear/uicraft/releases).
2. Open the DMG and drag **UICraft.app** into `/Applications`.
3. Because v1.6.4 is currently ad-hoc signed (open-source community build without a paid Apple Developer ID), right-click `UICraft.app` → **Open** on first launch (or run `xattr -dr com.apple.quarantine /Applications/UICraft.app`).

### Build from Source (macOS 13+ / Xcode Command Line Tools)
```bash
git clone https://github.com/mofinnear/uicraft.git
cd uicraft
./uicraft-app/build_uicraft.sh            # Build universal binary & install to /Applications/UICraft.app
./uicraft-app/build_uicraft.sh --release 1.6.4  # Build universal DMG + SHA256SUMS.txt
```

---

## 🖥️ CLI Usage

```bash
# List all built-in icon packs
/Applications/UICraft.app/Contents/MacOS/UICraft --list-packs

# Apply a theme pack to ArtCraft Suite + beautify Launcher + refresh Dock
/Applications/UICraft.app/Contents/MacOS/UICraft --apply-pack flat-kawaii --beautify-launcher --refresh-dock

# Apply any custom image to any third-party macOS app non-destructively
/Applications/UICraft.app/Contents/MacOS/UICraft --set-icon "/Applications/SomeApp.app" "/path/to/icon.png"

# Restore all ArtCraft apps to original icons
/Applications/UICraft.app/Contents/MacOS/UICraft --restore-all --refresh-dock

# Run isolated self-tests (safe temporary directory, never modifies user configs)
/Applications/UICraft.app/Contents/MacOS/UICraft --self-test
```

---

## 🧩 ArtCraft Community App Compatibility

UICraft follows the [ArtCraft Launcher Community App guidelines](https://github.com/storytold/craft-launcher):
- Bundle ID: `io.github.mofinnear.uicraft`
- Universal macOS DMG naming: `uicraft-<version>-macos-universal.dmg`
- Verified `SHA256SUMS.txt` attached to every GitHub Release

---

## 📄 License

[AI Equilibrium License 1.0 (AEL-1.0)](https://github.com/mofinnear/ai-equilibrium-license) — see [LICENSE](LICENSE).
