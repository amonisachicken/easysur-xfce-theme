#!/usr/bin/env python3
"""Build the EasySur XFWM4 window-decoration PNGs.

The upstream WhiteSur XFWM4 artwork is flat (white in the light variant,
#373737 in the dark one).  EasySur replaces those flat fills with the same
vertical macOS 10.1x-style gray gradient used by the GTK 3/4 headerbars.

This script turns each master SVG into two variants (active window and
backdrop/inactive window), replaces the flat titlebar fills with a gradient,
recolors the frame border, adds the 1px bottom lip, and rasterizes every asset
at 1x, 1.5x and 2x with Inkscape.  The generated PNGs are committed, so end
users do not need Inkscape.
"""

from __future__ import annotations

import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
BUILD = HERE / ".build"

# name -> (variant, scheme)
#   variant: light | dark
#   scheme:  standard | nord
VARIANTS = {
    "Light": dict(
        variant="light",
        scheme="standard",
        active=("#f4f4f4", "#e6e6e6", "#d9d9d9"),
        inactive=("#fafafa", "#f1f1f1", "#ececec"),
        border_active="#b7b7b7",
        border_inactive="#cfcfcf",
        base_fill="#ffffff",
        fill_ids=("rect316", "path484"),
        border_old="#939393",
        lip_border_active="#b7b7b7",
        lip_border_inactive="#cfcfcf",
    ),
    "Dark": dict(
        variant="dark",
        scheme="standard",
        active=("#414141", "#373737", "#2e2e2e"),
        inactive=("#3a3a3a", "#353535", "#303030"),
        border_active="#191919",
        border_inactive="#232323",
        base_fill="#373737",
        border_old="#1a1a1a",
        lip_active="#4b4b4b",
        lip_inactive="#2b2b2b",
        lip_old="#4b4b4b",
        lip_border_active="#191919",
        lip_border_inactive="#232323",
    ),
    "Light-nord": dict(
        variant="light",
        scheme="nord",
        active=("#f4f6f9", "#e6e8ec", "#d8dce3"),
        inactive=("#fafbfd", "#f1f2f6", "#eceef2"),
        border_active="#b7b7b7",
        border_inactive="#cfcfcf",
        base_fill="#fbfcfd",
        fill_ids=("rect313", "path483"),
        border_old="#939393",
        lip_border_active="#b7b7b7",
        lip_border_inactive="#cfcfcf",
    ),
    "Dark-nord": dict(
        variant="dark",
        scheme="nord",
        active=("#353c4a", "#2e3440", "#272d38"),
        inactive=("#303744", "#2b323d", "#2a303b"),
        border_active="#191919",
        border_inactive="#232323",
        base_fill="#2e3440",
        border_old="#1a1a1a",
        lip_border_active="#191919",
        lip_border_inactive="#232323",
    ),
}

# suffix -> render DPI (96 dpi is the 1x XFWM4 artwork)
SCALES = {"": 96, "-hdpi": 144, "-xhdpi": 192}

ACTIVE_IDS = [
    "close-active", "close-prelight", "close-pressed",
    "hide-active", "hide-prelight", "hide-pressed",
    "maximize-active", "maximize-prelight", "maximize-pressed",
    "maximize-toggled-active", "maximize-toggled-prelight", "maximize-toggled-pressed",
    "menu-active", "menu-pressed",
    "shade-active", "shade-pressed",
    "stick-active", "stick-pressed",
    "title-1-active", "title-2-active", "title-3-active", "title-4-active", "title-5-active",
    "top-left-active", "top-right-active",
    "left-active", "right-active", "bottom-active",
    "bottom-left-active", "bottom-right-active",
]

INACTIVE_IDS = [
    "close-inactive",
    "hide-inactive",
    "maximize-inactive",
    "maximize-toggled-inactive",
    "menu-inactive",
    "shade-inactive",
    "stick-inactive",
    "title-1-inactive", "title-2-inactive", "title-3-inactive",
    "title-4-inactive", "title-5-inactive",
    "top-left-inactive", "top-right-inactive",
    "left-inactive", "right-inactive", "bottom-inactive",
    "bottom-left-inactive", "bottom-right-inactive",
]

GRADIENT = """  <linearGradient id="easysur-titlebar" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="{top}" />
    <stop offset="0.55" stop-color="{mid}" />
    <stop offset="1" stop-color="{bottom}" />
  </linearGradient>
"""


def insert_gradient(svg: str, stops: tuple[str, str, str]) -> str:
    if "easysur-titlebar" in svg:
        raise SystemExit("master SVG already contains the EasySur gradient")
    block = GRADIENT.format(top=stops[0], mid=stops[1], bottom=stops[2])
    if "</defs>" in svg:
        return svg.replace("</defs>", block + "  </defs>", 1)
    # Some upstream masters have an empty self-closing <defs ... />.
    match = re.search(r"<defs([^>]*?)\s*/>", svg)
    if match:
        return svg[: match.start()] + f"<defs{match.group(1)}>" + block + "  </defs>" + svg[match.end() :]
    # The compact masters have no defs at all; insert one after the root <svg ...>.
    match = re.search(r"<svg[^>]*>", svg)
    if not match:
        raise SystemExit("could not locate the root <svg> element")
    return svg[: match.end()] + "\n  <defs>" + block + "  </defs>" + svg[match.end() :]


def replace_fill_for_id(svg: str, element_id: str, new_fill: str) -> str:
    """Replace the fill attribute of the element carrying ``element_id``."""
    # Match the element containing the id, in either attribute order.
    pattern = re.compile(
        r"<(?P<tag>[a-zA-Z]+)(?P<attrs>[^>]*\bid=\"%s\"[^>]*)>" % re.escape(element_id)
    )
    match = pattern.search(svg)
    if not match:
        raise SystemExit(f"element id {element_id!r} not found")
    attrs = match.group("attrs")
    if 'fill="' not in attrs:
        raise SystemExit(f"element id {element_id!r} has no fill")
    new_attrs = re.sub(r'fill="[^"]*"', f'fill="{new_fill}"', attrs, count=1)
    start, end = match.span("attrs")
    return svg[:start] + new_attrs + svg[end:]


def build_variant(name: str, state: str) -> Path:
    cfg = VARIANTS[name]
    src = HERE / f"assets-{name}.svg"
    svg = src.read_text(encoding="utf-8")
    stops = cfg["active"] if state == "active" else cfg["inactive"]
    border = cfg["border_active"] if state == "active" else cfg["border_inactive"]
    svg = insert_gradient(svg, stops)

    if "fill_ids" in cfg:
        # The light masters use a distinct id for the shared button/title
        # background (inside g4206) and for the rounded top-left corner fill.
        for element_id in cfg["fill_ids"]:
            svg = replace_fill_for_id(svg, element_id, "url(#easysur-titlebar)")
    else:
        # In the dark masters the flat background color is used only by the
        # titlebar/button background and the rounded corner.
        svg = svg.replace(f'fill="{cfg["base_fill"]}"', 'fill="url(#easysur-titlebar)"')

    svg = svg.replace(f'fill="{cfg["border_old"]}"', f'fill="{border}"')
    if "lip_old" in cfg and "lip_active" in cfg:
        lip = cfg["lip_active"] if state == "active" else cfg["lip_inactive"]
        svg = svg.replace(f'fill="{cfg["lip_old"]}"', f'fill="{lip}"')
    # Soften the old flat-white 1px highlight so it reads as glass on gray.
    svg = re.sub(
        r'(<rect\b[^>]*id="rect31[35]"[^>]*?opacity=)"0\.65"',
        r'\1"0.35"',
        svg,
    )

    out = BUILD / f"assets-{name}-{state}.svg"
    out.write_text(svg, encoding="utf-8")
    return out


LIP_IDS = (
    "title-", "top-left-", "top-right-",
    "close-", "hide-", "maximize-", "menu-", "shade-", "stick-",
)


def add_bottom_lip(outdir: Path, ids: list[str], color: str) -> None:
    """Draw the 1px macOS-style lip between the titlebar and the content."""
    rgb = tuple(int(color[i : i + 2], 16) for i in (1, 3, 5))
    for asset_id in ids:
        if not asset_id.startswith(LIP_IDS):
            continue
        path = outdir / f"{asset_id}.png"
        with Image.open(path) as source:
            image = source.convert("RGBA")
        width, height = image.size
        ImageDraw.Draw(image).rectangle(
            [0, height - 1, width - 1, height - 1], fill=(*rgb, 255)
        )
        image.save(path)


def _render_one(svg: Path, asset_id: str, outdir: Path, dpi: int) -> None:
    subprocess.run(
        [
            "inkscape",
            str(svg),
            "--export-id", asset_id,
            "--export-id-only",
            "-d", str(dpi),
            "-o", str(outdir / f"{asset_id}.png"),
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def render(svg: Path, ids: list[str], outdir: Path, dpi: int, jobs: int = 1) -> None:
    outdir.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        futures = [pool.submit(_render_one, svg, asset_id, outdir, dpi) for asset_id in ids]
        for future in futures:
            future.result()


def main() -> int:
    if not shutil.which("inkscape"):
        print("error: inkscape is required to rasterize the XFWM4 artwork", file=sys.stderr)
        return 1
    BUILD.mkdir(exist_ok=True)
    for name in VARIANTS:
        active_svg = build_variant(name, "active")
        inactive_svg = build_variant(name, "inactive")
        for suffix, dpi in SCALES.items():
            outdir = HERE / f"assets-{name}{suffix}"
            if outdir.exists():
                shutil.rmtree(outdir)
            render(active_svg, ACTIVE_IDS, outdir, dpi)
            render(inactive_svg, INACTIVE_IDS, outdir, dpi)
            add_bottom_lip(outdir, ACTIVE_IDS, VARIANTS[name]["lip_border_active"])
            add_bottom_lip(outdir, INACTIVE_IDS, VARIANTS[name]["lip_border_inactive"])
            print(f"rendered {outdir.name}: {len(ACTIVE_IDS) + len(INACTIVE_IDS)} assets @ {dpi} dpi")
    print("done")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
