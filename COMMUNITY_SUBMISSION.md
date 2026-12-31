# Submitting UICraft to ArtCraft Launcher Community Apps

This document summarizes the exact metadata and checklist required to submit **UICraft** to the official [ArtCraft Launcher](https://github.com/storytold/craft-launcher) **Community Apps** tab (alongside `SolidCraft`, `MailCraft`, and `NoteCraft`).

## 1. Proposed Catalog Entry (`launcher-catalog.toml`)

```toml
[[apps]]
id = "uicraft"
name = "UICraft"
tagline = "Kawaii UI & app icon studio for ArtCraft and macOS"
color = [236, 72, 153]
ink_light = [190, 24, 93]
ink_dark = [244, 114, 182]
repo = "mofinnear/uicraft"
kind = "community"
publisher = "mofinnear"
bundle = "io.github.mofinnear.uicraft"
site = "https://github.com/mofinnear/uicraft"
mac_bundle_name = "UICraft"
# mac_team omitted (open-only on macOS until Apple Developer ID notarization is added, same as MailCraft & NoteCraft)
```

## 2. Compliance Checklist

- [x] Open-source GitHub repository (`https://github.com/mofinnear/uicraft`, MIT License)
- [x] GitHub Release with standard asset naming: `uicraft-1.0.0-macos-universal.dmg` (Universal `arm64` + `x86_64`)
- [x] `SHA256SUMS.txt` attached to every GitHub Release
- [x] Own reverse-DNS Bundle ID (`io.github.mofinnear.uicraft`, not `ai.storyteller.*`)
- [x] Community catalog icon (`assets/uicraft-512.png`, 512×512 PNG, < 256 KiB)
- [ ] Optional upgrade: Apple Developer ID signing + Notarization (enables 1-click install/update inside ArtCraft Launcher; without it, Launcher supports open-only mode like MailCraft and NoteCraft).

## 3. How to Submit

Open a Community App inclusion request in [`storytold/craft-launcher` Issues / Discussions](https://github.com/storytold/craft-launcher/issues) or in the [ArtCraft Discord](https://discord.gg/artcraft) linking to `https://github.com/mofinnear/uicraft` and the latest Release.
