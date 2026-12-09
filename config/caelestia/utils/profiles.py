"""Perfis de tema do Caelestia.

Um perfil define COMO as cores geradas (wallpaper ou esquema fixo) são ajustadas:

    variant     variante do Material You (ou "auto" = decide pelo wallpaper)
    mode        "dark" / "light" (ou "auto" = decide pelo wallpaper)
    saturation  -1..1  menos/mais cor
    darkness    -1..1  superfícies mais escuras (+) ou mais claras (-)
    warmth      -1..1  tom quente (+, menos luz azul) ou frio (-)

O ajuste é reaplicado automaticamente a cada troca de wallpaper/esquema,
porque é chamado de dentro de Scheme._update_colours().
"""

import colorsys
import json
from dataclasses import dataclass, fields, replace
from datetime import datetime

from caelestia.utils.paths import atomic_dump, c_state_dir, get_config

profile_path = c_state_dir / "profile.json"

VARIANTS = (
    "auto",
    "tonalspot",
    "vibrant",
    "expressive",
    "fidelity",
    "fruitsalad",
    "monochrome",
    "neutral",
    "rainbow",
    "content",
)
MODES = ("auto", "dark", "light")
RANGES = {"saturation": (-1.0, 1.0), "darkness": (-1.0, 1.0), "warmth": (-1.0, 1.0)}
TUNABLE = ("variant", "mode", "saturation", "darkness", "warmth")


@dataclass(frozen=True)
class Profile:
    label: str
    description: str
    variant: str = "auto"
    mode: str = "auto"
    saturation: float = 0.0
    darkness: float = 0.0
    warmth: float = 0.0


BUILTIN: dict[str, Profile] = {
    "auto": Profile("Automático", "Segue o wallpaper (comportamento padrão)"),
    "mono": Profile("Preto e branco", "Monocromático elegante, zero distração", "monochrome", "dark", darkness=0.3),
    "foco": Profile("Foco / Trabalho", "Cores suaves e neutras para longas sessões", "neutral", saturation=-0.2),
    "vibrante": Profile("Vibrante", "Cores intensas e expressivas", "vibrant", saturation=0.25),
    "gamer": Profile("Gamer", "Escuro com destaque forte", "expressive", "dark", saturation=0.2, darkness=0.5),
    "noturno": Profile(
        "Noturno", "Escuro, quente e com menos luz azul", "tonalspot", "dark", -0.1, 0.4, 0.6
    ),
    "leitura": Profile(
        "Leitura", "Claro, quente e de baixo contraste para os olhos", "tonalspot", "light", -0.15, 0.15, 0.5
    ),
    "cinema": Profile("Cinema", "Escuro profundo com destaque discreto", "content", "dark", -0.1, 0.8),
    "dia": Profile("Dia claro", "Modo claro de alto conforto", "tonalspot", "light"),
    "oled": Profile("OLED", "Preto quase puro, economiza bateria e descansa a vista", "neutral", "dark", darkness=1.0),
}

DEFAULT_SCHEDULE = {"06:00": "auto", "19:00": "foco", "22:00": "noturno"}


# ---------------------------------------------------------------- validação


def sanitize(key: str, value):
    """Valida e normaliza um ajuste. Levanta ValueError se inválido."""
    if key in RANGES:
        try:
            v = float(value)
        except (TypeError, ValueError):
            raise ValueError(f"{key} precisa ser um número entre {RANGES[key][0]:g} e {RANGES[key][1]:g}")
        if v != v:  # NaN
            raise ValueError(f"{key} inválido")
        lo, hi = RANGES[key]
        return max(lo, min(hi, v))
    if key == "variant":
        if value not in VARIANTS:
            raise ValueError(f"variante inválida: {value}. Opções: {', '.join(VARIANTS)}")
        return value
    if key == "mode":
        if value not in MODES:
            raise ValueError(f"modo inválido: {value}. Opções: {', '.join(MODES)}")
        return value
    raise ValueError(f"ajuste desconhecido: {key}")


# ------------------------------------------------------------------ estado


def load_state() -> dict:
    try:
        data = json.loads(profile_path.read_text())
        if isinstance(data, dict):
            return data
    except (OSError, json.JSONDecodeError):
        pass
    return {}


def save_state(state: dict) -> None:
    atomic_dump(profile_path, state)


def user_profiles() -> dict[str, Profile]:
    """Perfis próprios definidos em ~/.config/caelestia/cli.json -> "profiles"."""
    raw = get_config().get("profiles", {})
    out: dict[str, Profile] = {}
    if not isinstance(raw, dict):
        return out
    for key, data in raw.items():
        if not isinstance(data, dict):
            continue
        base = BUILTIN.get(data.get("base", "auto"), BUILTIN["auto"])
        changes = {
            "label": str(data.get("label", key)),
            "description": str(data.get("description", "Perfil personalizado")),
        }
        for k in TUNABLE:
            if k in data:
                try:
                    changes[k] = sanitize(k, data[k])
                except ValueError:
                    pass
        out[str(key)] = replace(base, **changes)
    return out


def all_profiles() -> dict[str, Profile]:
    return {**BUILTIN, **user_profiles()}


def current_name() -> str:
    name = load_state().get("name", "auto")
    return name if name in all_profiles() else "auto"


def current_profile() -> Profile:
    profile = all_profiles()[current_name()]
    changes = {}
    tweaks = load_state().get("tweaks", {})
    if isinstance(tweaks, dict):
        for k, v in tweaks.items():
            try:
                changes[k] = sanitize(k, v)
            except ValueError:
                pass
    return replace(profile, **changes) if changes else profile


def resolve_mode_variant(auto_mode: str | None, auto_variant: str | None) -> tuple[str | None, str | None]:
    """Perfil manda; "auto" cai no que o wallpaper sugeriu."""
    p = current_profile()
    return (p.mode if p.mode != "auto" else auto_mode, p.variant if p.variant != "auto" else auto_variant)


# ------------------------------------------------------- operações de cor


def _hex_ok(v) -> bool:
    return isinstance(v, str) and len(v) == 6 and all(c in "0123456789abcdefABCDEF" for c in v)


def _to_rgb(h: str) -> tuple[float, float, float]:
    return tuple(int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))  # type: ignore[return-value]


def _to_hex(rgb) -> str:
    return "".join(f"{round(max(0.0, min(1.0, c)) * 255):02x}" for c in rgb)


def _luminance(rgb) -> float:
    def lin(c: float) -> float:
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4

    r, g, b = (lin(c) for c in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def _contrast(a, b) -> float:
    la, lb = _luminance(a), _luminance(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)


def _mix(a, b, w: float):
    return tuple(x * (1 - w) + y * w for x, y in zip(a, b))


def _warm(rgb, warmth: float, weight: float):
    target = (1.0, 0.67, 0.31) if warmth > 0 else (0.35, 0.59, 1.0)
    return _mix(rgb, target, abs(warmth) * weight)


def _shade(rgb, d: float, dark: bool):
    """d>0 escurece (multiplica o RGB, preservando matiz e saturação); d<0 clareia (mistura com branco)."""
    if d >= 0:
        k = 1 - (0.88 if dark else 0.20) * d
        return tuple(c * k for c in rgb)
    return _mix(rgb, (1.0, 1.0, 1.0), (0.25 if dark else 0.80) * -d)


_KEEP_EXACT = {"text", "subtext0", "subtext1", "outline", "outlineVariant", "shadow", "scrim", "term7", "term15"}
_KEEP_PREFIX = ("inverse", "success", "error")


def _is_on(name: str) -> bool:
    return len(name) > 2 and name.startswith("on") and name[2].isupper()


def _is_kept(name: str) -> bool:
    return (
        name in _KEEP_EXACT
        or name.startswith(_KEEP_PREFIX)
        or _is_on(name)
        or "paletteKeyColor" in name
    )


def _is_surface(name: str) -> bool:
    if name in ("background", "base", "mantle", "crust", "term0"):
        return True
    return name != "surfaceTint" and name.startswith(("surface", "overlay"))


def _fix_contrast(orig: dict[str, str], out: dict[str, str]) -> None:
    """Se o ajuste estragou a legibilidade de um par onX/X, corrige o onX."""
    for name in [n for n in out if _is_on(n)]:
        base = name[2].lower() + name[3:]
        if base not in out or not _hex_ok(out[name]) or not _hex_ok(out[base]):
            continue
        fg, bg = _to_rgb(out[name]), _to_rgb(out[base])
        new = _contrast(fg, bg)
        if new >= 4.5:
            continue
        if _hex_ok(orig.get(name)) and _hex_ok(orig.get(base)):
            if new >= _contrast(_to_rgb(orig[name]), _to_rgb(orig[base])) - 0.01:
                continue  # já era assim antes do ajuste
        h, _, s = colorsys.rgb_to_hls(*fg)
        options = [colorsys.hls_to_rgb(h, 0.95, s * 0.5), colorsys.hls_to_rgb(h, 0.08, s * 0.5)]
        out[name] = _to_hex(max(options, key=lambda c: _contrast(c, bg)))


def _post_process(colours: dict[str, str], mode: str) -> dict[str, str]:
    p = current_profile()
    if not (p.saturation or p.darkness or p.warmth):
        return colours

    dark = mode != "light"
    out = dict(colours)

    for name, value in colours.items():
        if not _hex_ok(value) or _is_kept(name):
            continue
        surface = _is_surface(name)
        rgb = _to_rgb(value)
        if p.warmth:
            rgb = _warm(rgb, p.warmth, 0.10 if surface else 0.15)
        if p.saturation:
            h, sat, v = colorsys.rgb_to_hsv(*rgb)
            sat = max(0.0, min(1.0, sat * (1 + p.saturation * (0.5 if surface else 1.0))))
            rgb = colorsys.hsv_to_rgb(h, sat, v)
        if surface and p.darkness:
            rgb = _shade(rgb, p.darkness, dark)
        out[name] = _to_hex(rgb)

    _fix_contrast(colours, out)
    return out


def post_process(colours: dict[str, str], mode: str) -> dict[str, str]:
    """Aplica o perfil ativo. Nunca quebra o tema: em erro devolve as cores originais."""
    try:
        return _post_process(colours, mode)
    except Exception:
        return colours


# ------------------------------------------------------------ aplicação


def refresh(follow: bool = True) -> None:
    """Regenera e aplica as cores com o perfil atual.

    follow=True  também reavalia modo/variante (troca de perfil)
    follow=False só reaplica os ajustes de cor (saturação/escuridão/calor)
    """
    from caelestia.utils.scheme import get_scheme, get_scheme_modes
    from caelestia.utils.theme import apply_colours

    scheme = get_scheme()

    if follow:
        smart: dict = {}
        if scheme.name == "dynamic":
            from caelestia.utils.wallpaper import get_current_smart_opts

            smart = get_current_smart_opts()
        mode, variant = resolve_mode_variant(smart.get("mode"), smart.get("variant"))
        if mode and mode in get_scheme_modes():
            scheme._mode = mode
        if variant and scheme.name == "dynamic":
            scheme._variant = variant

    scheme.update_colours()
    apply_colours(scheme.colours, scheme.mode)


def apply_profile(name: str) -> None:
    if name not in all_profiles():
        raise ValueError(f'perfil inválido: "{name}". Opções: {", ".join(all_profiles())}')
    state = load_state()
    state["name"] = name
    state["tweaks"] = {}
    save_state(state)
    refresh(follow=True)


def set_tweak(key: str, value) -> None:
    clean = sanitize(key, value)
    state = load_state()
    state.setdefault("tweaks", {})[key] = clean
    save_state(state)
    refresh(follow=key in ("mode", "variant"))


def reset_tweaks() -> None:
    state = load_state()
    state["tweaks"] = {}
    save_state(state)
    refresh(follow=True)


# -------------------------------------------------------------- horário


def scheduled_name(now: datetime | None = None) -> str:
    cfg = get_config().get("profileSchedule")
    table = cfg if isinstance(cfg, dict) and cfg else DEFAULT_SCHEDULE
    entries = sorted((str(t), str(n)) for t, n in table.items())
    cur = (now or datetime.now()).strftime("%H:%M")
    pick = None
    for t, n in entries:
        if t <= cur:
            pick = n
    return pick if pick is not None else entries[-1][1]


def tick() -> str | None:
    """Troca de perfil conforme o horário, se o modo por horário estiver ligado."""
    state = load_state()
    if not state.get("schedule"):
        return None
    name = scheduled_name()
    if name not in all_profiles() or name == current_name():
        return None
    apply_profile(name)
    return name
