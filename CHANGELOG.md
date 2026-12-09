# Changelog

## v1.0.0 — 2026-12-09

First release of the EasySur XFCE port.

### Added

- XFWM4 window decorations with the EasySur macOS 10.1x-style titlebar
  gradient:
  - Light: `#f4f4f4 → #e6e6e6 → #d9d9d9`, border `#b7b7b7`
  - Dark: `#414141 → #373737 → #2e2e2e`, border `#191919`
  - Backdrop gradients `#fafafa → #ececec` and `#3a3a3a → #303030`
  - Nord light/dark gradients
- Traffic-light close/minimize/maximize buttons with active, hover and pressed
  states, plus inactive variants.
- A 1px macOS-style lip between the titlebar and the window content.
- Rounded top corners and a matching frame border color.
- XFWM4 artwork at 1x, 1.5x and 2x in sibling `-hdpi` / `-xhdpi` theme
  directories.
- `src/assets/xfwm4/make-assets.py` to rebuild the artwork from the master SVGs
  (Inkscape + Pillow).
- XFCE-focused installer with `--apply`, `--no-terminal`, `--libadwaita` and
  `--uninstall`.
- `tweaks.sh` to apply the GTK/XFWM4 theme, the terminal palette and the
  macOS-style window-button layout.
- `EasySur Light` and `EasySur Dark` xfce4-terminal color schemes.
- A nearly opaque XFCE panel background with readable text in both variants.
- GTK 2/3/4 sources, accent variants, normal/solid opacity and Nord from
  EasySur.
- Pre-built Light/Dark release archives (`themes` and `terminal`).

### Changed

- The XFCE panel no longer relies on the stock translucent WhiteSur panel with
  white text; it uses a 92%-opaque theme-colored background and matching text.
- The default `panel_font` is now `black` so the light panel gets dark text
  (the dark panel still gets white text through `$panel_text`).
- Frame title text colors are tuned for the gray gradient: `#3d3d3d` active and
  `#777777` inactive in the light theme.

### Notes

- This repository intentionally ships no GNOME Shell, Cinnamon, MATE, Labwc or
  Plank assets. Those remain in
  [easysur-gtk-theme](https://github.com/amonisachicken/easysur-gtk-theme).
- Icons and cursors are not included, as in EasySur.
