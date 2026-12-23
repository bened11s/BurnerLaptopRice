#!/usr/bin/env python3
"""rice-theme-render.py – statische Farbschemata von Hyprland-Rice rendern.

Die Schema-Dateien liegen unter config/themes/schemes/<name>/<flavour>/<mode>.txt
und enthalten Material-You-Rollen als "key hex" (camelCase). Dieses Skript
konvertiert sie in die von den matugen-Templates erwartete Struktur und rendert
alle Cinder-Farbdateien, ohne die Originalpalette neu zu berechnen.

Aufrufe:
  rice-theme-render.py schemes
      JSON-Liste aller statischen Schemata inkl. Vorschaufarben
  rice-theme-render.py render <name> <flavour> <mode> <rice_dir> <home_dir>
      Farbdateien aus dem Schema schreiben
"""

from __future__ import annotations

import json
import os
import re
import sys
import tempfile
from pathlib import Path

HEX_RE = re.compile(r"^[0-9a-fA-F]{6}$")
LOOP_RE = re.compile(r"<\*\s*for name, value in colors\s*\*>(.*?)<\*\s*endfor\s*\*>", re.S)
PLACEHOLDER_RE = re.compile(
    r"\{\{\s*colors\.([A-Za-z0-9_]+)\.default\.(hex_stripped|hex)\s*\}\}"
)

# Rolle -> Ausgabedatei relativ zu den jeweiligen Basispfaden
TEMPLATES = [
    ("hypr-colors.lua", "config/hypr/colors.lua"),
    ("hyprlock-colors.conf", "config/hypr/hyprlock-colors.conf"),
    ("waybar-colors.css", "config/waybar/colors.css"),
    ("kitty-colors.conf", "config/kitty/colors.conf"),
    ("rofi-colors.rasi", "config/rofi/colors.rasi"),
    ("rofi-menu.rasi", "config/rofi/menu.rasi"),
    ("mako-colors.conf", "config/mako/colors.conf"),
    ("fastfetch.jsonc", "config/fastfetch/config.jsonc"),
]


def snake(key: str) -> str:
    return re.sub(r"(?<!^)(?=[A-Z])", "_", key).lower()


def schemes_root(rice_dir: str | Path) -> Path:
    return Path(rice_dir) / "config" / "themes" / "schemes"


def read_scheme(path: Path) -> dict[str, str]:
    colours: dict[str, str] = {}
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or line.startswith("//"):
            continue
        parts = line.split()
        if len(parts) < 2:
            continue
        key, value = parts[0], parts[1].lstrip("#")
        if not HEX_RE.match(value):
            continue
        colours[snake(key)] = "#" + value.lower()
    # Allen Cinder-Templates fehlt nur source_color; aus primary ableiten.
    colours.setdefault("source_color", colours.get("primary", "#000000"))
    return colours


def scheme_path(rice_dir: str | Path, name: str, flavour: str, mode: str) -> Path:
    return schemes_root(rice_dir) / name / flavour / f"{mode}.txt"


def scheme_list(rice_dir: str | Path) -> list[dict]:
    root = schemes_root(rice_dir)
    entries: list[dict] = []
    if not root.is_dir():
        return entries
    for path in sorted(root.glob("*/*/*.txt")):
        try:
            name = path.parent.parent.name
            flavour = path.parent.name
            mode = path.stem
            colours = read_scheme(path)
        except OSError:
            continue
        if "background" not in colours or "primary" not in colours:
            continue
        preview = {
            key: colours.get(key, colours.get("primary", "#000000"))
            for key in (
                "background",
                "surface",
                "surface_container",
                "surface_container_high",
                "primary",
                "on_primary",
                "secondary",
                "tertiary",
                "on_surface",
                "on_surface_variant",
                "source_color",
            )
        }
        entries.append(
            {
                "key": f"{name}/{flavour}/{mode}",
                "name": name,
                "flavour": flavour,
                "mode": mode,
                "label": name if flavour == "default" else f"{name} {flavour}",
                "colours": preview,
            }
        )
    return entries


def render_text(template: str, colours: dict[str, str]) -> str:
    def render_loop(match: re.Match) -> str:
        chunk = match.group(1)
        out = []
        for name, hex_value in colours.items():
            item = chunk.replace("{{name}}", name)
            item = item.replace("{{value.default.hex_stripped}}", hex_value.lstrip("#"))
            item = item.replace("{{value.default.hex}}", hex_value)
            out.append(item)
        return "".join(out)

    text = LOOP_RE.sub(render_loop, template)

    def render_value(match: re.Match) -> str:
        key, kind = match.group(1), match.group(2)
        value = colours.get(key)
        if value is None:
            raise KeyError(key)
        return value.lstrip("#") if kind == "hex_stripped" else value

    return PLACEHOLDER_RE.sub(render_value, text)


def atomic_write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(prefix=f".{path.name}.", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            fh.write(text)
        os.replace(tmp, path)
    except Exception:
        try:
            os.unlink(tmp)
        except OSError:
            pass
        raise


def render(rice_dir: str, home_dir: str, name: str, flavour: str, mode: str) -> None:
    path = scheme_path(rice_dir, name, flavour, mode)
    if not path.is_file():
        raise FileNotFoundError(f"Schema nicht gefunden: {path}")
    colours = read_scheme(path)
    templates_dir = Path(rice_dir) / "config" / "matugen" / "templates"
    for template_name, rel_out in TEMPLATES:
        template = (templates_dir / template_name).read_text(encoding="utf-8")
        atomic_write(Path(rice_dir) / rel_out, render_text(template, colours))
    gtk_template = (templates_dir / "gtk-colors.css").read_text(encoding="utf-8")
    gtk_css = render_text(gtk_template, colours)
    for version in ("3.0", "4.0"):
        atomic_write(Path(home_dir) / ".config" / f"gtk-{version}" / "burner-colors.css", gtk_css)


def main(argv: list[str]) -> int:
    if len(argv) >= 2 and argv[1] == "schemes":
        rice_dir = argv[2] if len(argv) > 2 else str(Path(__file__).resolve().parent.parent)
        json.dump(scheme_list(rice_dir), sys.stdout, ensure_ascii=False)
        sys.stdout.write("\n")
        return 0
    if len(argv) >= 7 and argv[1] == "render":
        try:
            render(argv[5], argv[6], argv[2], argv[3], argv[4])
        except (OSError, KeyError, ValueError) as exc:
            print(f"rice-theme-render: {exc}", file=sys.stderr)
            return 1
        return 0
    print(
        "usage: rice-theme-render.py schemes [rice_dir] | "
        "render <name> <flavour> <mode> <rice_dir> <home_dir>",
        file=sys.stderr,
    )
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
