<h1 align="center"> EasySur XFCE Theme </h1>

<p align="center">
  <a href="https://github.com/amonisachicken/easysur-xfce-theme/releases"><img src="https://img.shields.io/github/v/release/amonisachicken/easysur-xfce-theme?display_name=tag" alt="Release"/></a>
  <a href="https://github.com/amonisachicken/easysur-xfce-theme/blob/main/LICENSE"><img src="https://img.shields.io/github/license/amonisachicken/easysur-xfce-theme" alt="License"/></a>
</p>

<br>
<p align="center"> <b> EasySur, ported to XFCE — macOS 10.1x-style gray gradient XFWM4 decorations for the softer WhiteSur fork </b> </p>
<br>

EasySur XFCE Theme brings [EasySur](https://github.com/amonisachicken/easysur-gtk-theme)
to XFCE. The GTK 2/3/4 theme is the same palette as EasySur, and the missing
piece — XFWM4 window decorations — is rebuilt from scratch: the flat white
titlebar of upstream WhiteSur is replaced by the gentle vertical gray gradient
used by macOS 10.10–10.14 (Yosemite through Mojave), with matching backdrop
colors, traffic-light buttons and a thin macOS-style lip.

> 中文简介：这是 EasySur 的 XFCE 移植版。GTK 2/3/4 沿用 EasySur 配色，重点补齐了
> XFWM4 窗口装饰：把 WhiteSur 原来的纯白/纯深灰标题栏换成 macOS 10.1x 风格的纵向
> 灰色渐变，并配套 XFCE 面板、终端配色和 HiDPI 资源。

<table align="center">
  <tr>
    <td align="center"><img src="docs/easysur-xfce-light.png" alt="EasySur XFCE Light"/><br/><b>EasySur-Light</b></td>
    <td align="center"><img src="docs/easysur-xfce-dark.png" alt="EasySur XFCE Dark"/><br/><b>EasySur-Dark</b></td>
  </tr>
</table>

## What's in the box

| Component | What EasySur adds |
|:--|:--|
| **XFWM4** | Gradient titlebar for active and inactive windows, traffic-light buttons with hover/pressed states, rounded top corners, 1px bottom lip, drop shadow. Artwork at 1x, 1.5x and 2x. |
| **GTK 2 / 3 / 4** | The complete EasySur GTK theme, including Thunar, XfceHeading, Whisker Menu, Xfdesktop, xfce4-session dialogs and the XFCE panel styles already present upstream. |
| **XFCE panel** | A nearly opaque panel background with dark text on the light variant and light text on the dark variant, so the panel stays readable on any wallpaper. |
| **xfce4-terminal** | `EasySur Light` and `EasySur Dark` color schemes, installed automatically; `tweaks.sh -t` applies them to the running session. |
| **Variants** | Light/Dark, standard/nord, normal/solid opacity, nine accent colors, normal/alt window buttons, libadwaita support. |
| **HiDPI** | Sibling `EasySur-*-hdpi` and `EasySur-*-xhdpi` theme directories with 1.5x / 2x XFWM4 artwork. |

### The titlebar

<p align="center">
  <img src="docs/xfwm4-titlebar-light.png" alt="EasySur XFWM4 light titlebar"/>
  <img src="docs/xfwm4-titlebar-dark.png" alt="EasySur XFWM4 dark titlebar"/>
</p>

| | Gradient (top → 55% → bottom) | Border | Backdrop gradient |
|:--|:--|:--|:--|
| **Light** | `#f4f4f4` → `#e6e6e6` → `#d9d9d9` | `#b7b7b7` | `#fafafa` → `#f1f1f1` → `#ececec` |
| **Dark** | `#414141` → `#373737` → `#2e2e2e` | `#191919` | `#3a3a3a` → `#353535` → `#303030` |
| **Nord light** | `#f4f6f9` → `#e6e8ec` → `#d8dce3` | `#b7b7b7` | `#fafbfd` → `#f1f2f6` → `#eceef2` |
| **Nord dark** | `#353c4a` → `#2e3440` → `#272d38` | `#191919` | `#303744` → `#2b323d` → `#2a303b` |

The same palette is used by the GTK 3/4 headerbars, Granite and the Metacity
themes from EasySur, so native CSD windows and XFWM4-decorated windows match.

<p align="center">
  <img src="docs/panel-light.png" alt="EasySur XFCE light panel"/>
  <img src="docs/panel-dark.png" alt="EasySur XFCE dark panel"/>
</p>

### Nord

`-s nord` builds the blue-gray Nord variant with the same XFWM4 gradient
treatment:

<p align="center">
  <img src="docs/easysur-xfce-nord.png" alt="EasySur XFCE Nord"/>
</p>

## Install

### Requirements

* `sassc` — to build the GTK stylesheets.
* XFCE 4.14 or newer. Tested on XFCE 4.20 (xfwm4 4.20.0, xfce4-panel 4.20.8,
  xfce4-terminal 1.2.0, Thunar 4.20.10) with GTK 3.24.52 and GTK 4.24.2.

The generated XFWM4 PNGs are committed, so Inkscape is **not** needed to install.

### From source

```bash
git clone https://github.com/amonisachicken/easysur-xfce-theme.git
cd easysur-xfce-theme

# Light + Dark, normal opacity, standard scheme, into ~/.local/share/themes
./install.sh

# Only Light, and apply it to the current XFCE session
./install.sh -c light --apply

# A blue accent with solid windows and alternative buttons
./install.sh -c light -t blue -o solid -a alt

# Nord
./install.sh -c light -c dark -s nord --apply
```

Then select the theme in both places:

1. **Settings → Appearance → Style** → `EasySur-Light` or `EasySur-Dark`
2. **Settings → Window Manager → Style** → the same name

The installer puts the GTK theme and the XFWM4 theme in the same directory, so
one selection covers both. `--apply` sets the XSETTINGS GTK theme and the XFWM4
theme through `xfconf-query`.

### From a release

Download `EasySur-XFCE-v1.0.0-themes.tar.xz` from the
[releases page](https://github.com/amonisachicken/easysur-xfce-theme/releases),
then:

```bash
mkdir -p "$HOME/.local/share/themes"
tar -xJf EasySur-XFCE-v1.0.0-themes.tar.xz -C "$HOME/.local/share/themes"
```

### Recommended XFCE tweaks

```bash
# macOS-style traffic lights on the left, no window-menu button
./tweaks.sh -b

# Apply the matching terminal palette
./tweaks.sh -t light      # or: -t dark

# Opaque window frames (xfwm4's default 90% frame opacity is see-through)
xfconf-query -c xfwm4 -p /general/frame_opacity -s 100
xfconf-query -c xfwm4 -p /general/inactive_opacity -s 100

# Use the light panel variant even when the panel's dark mode is on by default
xfconf-query -c xfce4-panel -p /panels/dark-mode -s false
```

The XFCE panel's **dark mode** switch chooses between the light and dark panel
palettes independently of the GTK theme. EasySur styles both; leave it on if
you want a dark panel with a light desktop.

## Customization

```
./install.sh [OPTIONS]

  -d, --dest DIR           destination theme directory
  -n, --name NAME          theme name (default: EasySur)
  -c, --color              light | dark            (repeatable, default: both)
  -o, --opacity            normal | solid          (default: normal)
  -a, --alt                normal | alt            (default: normal)
  -t, --theme              default | blue | purple | pink | red | orange |
                           yellow | green | grey    (repeatable)
  -s, --scheme             standard | nord         (repeatable)
  -l, --libadwaita         install GTK 4 CSS into ~/.config/gtk-4.0
      --apply              apply the first built variant to this session
      --no-terminal        skip xfce4-terminal color schemes
  -u, --uninstall          remove installed EasySur themes
  -h, --help               show help
```

`./uninstall.sh` is a shortcut for `./install.sh --uninstall`.

### libadwaita

GTK 4 apps that use libadwaita ignore the normal GTK theme. To theme them:

```bash
./install.sh -c light -l
```

This writes the GTK 4 stylesheet and assets into `~/.config/gtk-4.0`. Do not run
it with `sudo`.

## Rebuilding the XFWM4 artwork

The PNGs in `src/assets/xfwm4/assets-*` are generated from the four master SVGs.
To change the gradient or geometry:

```bash
cd src/assets/xfwm4
python3 make-assets.py
```

Requirements: `inkscape` (rasterization) and Python `Pillow` (adds the 1px
bottom lip). The script creates active/inactive variants of each SVG, renders
all 49 assets at 96/144/192 dpi, and writes the `assets-{Light,Dark}*` folders.

The script uses Inkscape rather than rsvg-convert because librsvg's
`--export-id` clips some hover-state glyphs in the upstream artwork.

## Notes and limitations

* EasySur ships window decorations and GTK styling only. It does not include
  icons, cursors or a Plank theme; pair it with WhiteSur's icon theme if you
  want the complete look.
* XFCE stores the GTK theme and the window-manager theme separately. Both are
  installed under the same name by this repo, but you still select them in two
  different settings dialogs (or use `--apply`).
* `frame_opacity` / `inactive_opacity` below 100 makes the gradient titlebar
  translucent. This is an XFWM4 setting, not a theme bug.
* The XFCE panel has no vibrancy like the macOS menu bar. EasySur therefore
  uses a nearly opaque panel (92%) instead of the fully transparent WhiteSur
  panel, which keeps text readable on light and dark wallpapers.
* HiDPI artwork is installed in sibling `-hdpi` / `-xhdpi` directories, matching
  the convention used by WhiteSur and xfwm4. If your XFCE session does not pick
  it up automatically, select the `EasySur-Light-hdpi` entry manually.

## Credits

* [WhiteSur GTK Theme](https://github.com/vinceliuice/WhiteSur-gtk-theme) by
  vinceliuice and contributors — the original design and the XFWM4 artwork this
  port starts from.
* [EasySur GTK Theme](https://github.com/amonisachicken/easysur-gtk-theme) — the
  gradient palette and the GTK 2/3/4 sources.
* Licensed under the MIT license, the same license as WhiteSur. See `LICENSE`
  and `COPYING`.
