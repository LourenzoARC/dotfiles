"""Degrade adaptativo: extrai paradas de cor do wallpaper (ou do tema) e aplica nas bordas/Zen."""

import colorsys
import math
import subprocess
from pathlib import Path

from caelestia.utils import profiles
from caelestia.utils.io import error, log
from caelestia.utils.paths import atomic_write, config_dir, get_config, wallpaper_thumbnail_path

DEFAULTS = {"enabled": False, "angle": 45, "stops": 3, "source": "wallpaper"}
conf_path = config_dir / "caelestia/gradient.conf"
source_line = "source = ~/.config/caelestia/gradient.conf"


def get_cfg() -> dict:
    g = profiles.load_state().get("gradient", {})
    return {**DEFAULTS, **(g if isinstance(g, dict) else {})}


def _hex(rgb) -> str:
    return "".join(f"{round(max(0.0, min(1.0, c)) * 255):02x}" for c in rgb)


def _tune(rgb, dark: bool):
    """Deixa a cor visivel como destaque: nem apagada, nem estourada."""
    h, s, v = colorsys.rgb_to_hsv(*rgb)
    if s >= 0.08:
        s = max(s, 0.45)
    v = max(v, 0.75) if dark else min(max(v, 0.35), 0.70)
    return colorsys.hsv_to_rgb(h, s, v)


def wall_stops(n: int, angle: int, dark: bool) -> list[str] | None:
    """Divide o wallpaper em faixas ao longo do angulo e pega a cor mais viva de cada faixa."""
    try:
        from PIL import Image

        img = Image.open(wallpaper_thumbnail_path).convert("RGB").resize((64, 64))
    except Exception:
        return None

    w, h = img.size
    px = img.load()
    a = math.radians(angle)
    dx, dy = math.cos(a), math.sin(a)
    proj = {(x, y): (x - w / 2) * dx + (y - h / 2) * dy for x in range(w) for y in range(h)}
    lo, hi = min(proj.values()), max(proj.values())
    span = (hi - lo) or 1.0

    acc = [[0.0, 0.0, 0.0, 0.0] for _ in range(n)]
    for (x, y), t in proj.items():
        r, g, b = (c / 255 for c in px[x, y])
        _, s, v = colorsys.rgb_to_hsv(r, g, b)
        wgt = (s * v) ** 2 + 1e-4
        i = min(n - 1, int((t - lo) / span * n))
        acc[i][0] += r * wgt
        acc[i][1] += g * wgt
        acc[i][2] += b * wgt
        acc[i][3] += wgt

    return [_hex(_tune(tuple(c / bucket[3] for c in bucket[:3]), dark)) for bucket in acc]


def scheme_stops(colours: dict[str, str], n: int) -> list[str]:
    keys = ["primary", "tertiary"] if n == 2 else ["primary", "secondary", "tertiary"]
    return [colours.get(k, colours["primary"]) for k in keys]


def _far(a: str, b: str) -> bool:
    ra = [int(a[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    rb = [int(b[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    return math.dist(ra, rb) > 0.14


def compute(colours: dict[str, str], mode: str, cfg: dict) -> list[str]:
    n = 2 if int(cfg["stops"]) == 2 else 3
    dark = mode != "light"
    fallback = scheme_stops(colours, n)
    stops = wall_stops(n, int(cfg["angle"]), dark) if cfg["source"] == "wallpaper" else None
    if not stops:
        stops = fallback
    else:
        for i in range(1, n):  # faixas parecidas demais viram cor do tema
            if not _far(stops[i - 1], stops[i]):
                stops[i] = fallback[i]
    out = profiles.post_process({f"g{i}": c for i, c in enumerate(stops)}, mode)
    return [out[f"g{i}"] for i in range(n)]


def apply(colours: dict[str, str], mode: str) -> None:
    cfg = get_cfg()
    if not cfg["enabled"]:
        return
    stops = compute(colours, mode, cfg)
    angle = int(cfg["angle"])

    rgba = " ".join(f"rgba({c}ff)" for c in stops)
    border = f"{rgba} {angle}deg"
    conf = "# gerado pelo caelestia-mood (degrade)\n"
    conf += "".join(f"$grad{i + 1} = {c}\n" for i, c in enumerate(stops))
    conf += f"general {{\n    col.active_border = {border}\n}}\n"
    atomic_write(conf_path, conf)

    try:
        subprocess.run(
            ["hyprctl", "keyword", "general:col.active_border", border],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=3,
        )
    except Exception:
        pass

    if get_config().get("theme", {}).get("enableZen", False):
        css = ":root {\n"
        css += "".join(f"  --cae-grad-{i + 1}: #{c};\n" for i, c in enumerate(stops))
        css += f"  --cae-gradient: linear-gradient({angle}deg, {', '.join('#' + c for c in stops)});\n}}\n"
        zen = Path.home() / ".zen"
        if zen.is_dir():
            for prefs in zen.glob("*/prefs.js"):
                atomic_write(prefs.parent / "chrome/caelestia-gradient.css", css)


def _swatch(c: str) -> str:
    return f"\x1b[48;2;{int(c[0:2], 16)};{int(c[2:4], 16)};{int(c[4:6], 16)}m  \x1b[0m"


def _ensure_sourced() -> None:
    user = config_dir / "caelestia/hypr-user.conf"
    try:
        text = user.read_text()
    except OSError:
        log(f"Adicione esta linha no fim da sua config do Hyprland: {source_line}")
        return
    if "caelestia/gradient.conf" not in text:
        user.write_text(text.rstrip("\n") + f"\n\n# degrade do caelestia-mood\n{source_line}\n")
        log(f"Linha adicionada em {user}")


def cli(args: list[str]) -> None:
    sub = args[0].lower() if args else "status"
    val = args[1].lower() if len(args) > 1 else ""
    state = profiles.load_state()
    g = get_cfg()

    if sub in ("on", "ligar"):
        g["enabled"] = True
    elif sub in ("off", "desligar"):
        g["enabled"] = False
    elif sub in ("angulo", "ângulo"):
        try:
            g["angle"] = int(val) % 360
        except ValueError:
            raise ValueError("angulo precisa ser um numero (0 a 359)")
    elif sub == "paradas":
        if val not in ("2", "3"):
            raise ValueError("paradas: 2 ou 3")
        g["stops"] = int(val)
    elif sub == "fonte":
        if val not in ("wallpaper", "tema"):
            raise ValueError("fonte: wallpaper ou tema")
        g["source"] = "wallpaper" if val == "wallpaper" else "scheme"
    elif sub != "status":
        raise ValueError("uso: degrade on | off | angulo N | paradas 2|3 | fonte wallpaper|tema | status")

    if sub != "status":
        state["gradient"] = g
        profiles.save_state(state)
        if g["enabled"]:
            _ensure_sourced()
        try:
            profiles.refresh(follow=False)
        except ValueError as e:
            error(e)

    g = get_cfg()
    line = f"degrade: {'ligado' if g['enabled'] else 'desligado'}, angulo {g['angle']}, {g['stops']} paradas, fonte {g['source']}"
    if g["enabled"]:
        try:
            from caelestia.utils.scheme import get_scheme

            s = get_scheme()
            line += "  " + "".join(_swatch(c) for c in compute(s.colours, s.mode, g))
        except Exception:
            pass
    log(line)
