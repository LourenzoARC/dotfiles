"""caelestia-mood: escolha o clima visual do desktop pelo terminal.

    caelestia-mood                      menu interativo
    caelestia-mood list                 perfis disponíveis
    caelestia-mood set noturno          aplica um perfil
    caelestia-mood set cinema --escuro 0.9
    caelestia-mood escuro 0.7           quão escuro (-1 claro ... 0 normal ... 1 preto)
    caelestia-mood mais-escuro          +0.1   (menos-escuro: -0.1)
    caelestia-mood saturacao -0.2       menos cor (-1 ... 1)
    caelestia-mood calor 0.5            tom quente / menos luz azul (-1 ... 1)
    caelestia-mood modo escuro|claro|auto
    caelestia-mood variante neutral
    caelestia-mood status
    caelestia-mood reset                zera os ajustes do perfil atual
    caelestia-mood hora on|off|agora    troca de perfil por horário
"""

import subprocess
import sys

from caelestia.utils import profiles
from caelestia.utils.io import error, info, log, warn
from caelestia.utils.paths import config_dir

ALIASES = {
    "escuro": "darkness",
    "escuridao": "darkness",
    "escuridão": "darkness",
    "saturacao": "saturation",
    "saturação": "saturation",
    "calor": "warmth",
    "modo": "mode",
    "variante": "variant",
}
WORDS = {"claro": "light", "escuro": "dark", "dark": "dark", "light": "light", "auto": "auto"}
SWATCH_KEYS = ("surface", "surfaceContainer", "primary", "secondary", "tertiary", "primaryContainer", "onSurface")
TIMER_NAME = "caelestia-mood"


def parse_value(key: str, raw: str):
    raw = raw.strip().lower()
    if key == "mode":
        return WORDS.get(raw, raw)
    if key == "variant":
        return raw
    pct = raw.endswith("%")
    num = raw.rstrip("%").replace(",", ".")
    try:
        v = float(num)
    except ValueError:
        raise ValueError(f'"{raw}" não é um número')
    return v / 100 if pct else v


def swatches(colours: dict[str, str]) -> str:
    out = ""
    for k in SWATCH_KEYS:
        c = colours.get(k)
        if c and len(c) == 6:
            out += f"\x1b[48;2;{int(c[0:2], 16)};{int(c[2:4], 16)};{int(c[4:6], 16)}m    \x1b[0m"
    return out


def current_swatches() -> str:
    try:
        from caelestia.utils.scheme import get_scheme

        return swatches(get_scheme().colours)
    except Exception:
        return ""


def describe(p: profiles.Profile) -> str:
    return (
        f"modo={p.mode} variante={p.variant} escuro={p.darkness:+.2f} "
        f"saturação={p.saturation:+.2f} calor={p.warmth:+.2f}"
    )


def run_refresh(action) -> bool:
    try:
        action()
        return True
    except ValueError as e:
        error(e)
    except Exception as e:
        error(f"falhou ao aplicar o tema: {e}")
    return False


def cmd_list() -> None:
    cur = profiles.current_name()
    for name, p in profiles.all_profiles().items():
        mark = "\x1b[32m●\x1b[0m" if name == cur else " "
        print(f" {mark} \x1b[1m{name:<10}\x1b[0m {p.label} — {p.description}")
        print(f"   \x1b[2m{describe(p)}\x1b[0m")


def cmd_status() -> None:
    name = profiles.current_name()
    p = profiles.current_profile()
    state = profiles.load_state()
    print(f"\x1b[1;36mPerfil:\x1b[0m {name} ({p.label})")
    print(f"  {describe(p)}")
    if state.get("tweaks"):
        print(f"  \x1b[2majustes manuais: {state['tweaks']}\x1b[0m")
    print(f"  horário automático: {'ligado' if state.get('schedule') else 'desligado'}")
    sw = current_swatches()
    if sw:
        print(f"  {sw}")


def cmd_set(args: list[str]) -> None:
    if not args:
        raise ValueError("faltou o nome do perfil (veja: caelestia-mood list)")
    name, rest = args[0], args[1:]
    tweaks: list[tuple[str, object]] = []
    i = 0
    while i < len(rest):
        flag = rest[i].lstrip("-")
        if flag not in ALIASES or i + 1 >= len(rest):
            raise ValueError(f"opção inválida: {rest[i]}")
        key = ALIASES[flag]
        tweaks.append((key, profiles.sanitize(key, parse_value(key, rest[i + 1]))))
        i += 2

    profiles.apply_profile(name)
    for key, value in tweaks:
        state = profiles.load_state()
        state.setdefault("tweaks", {})[key] = value
        profiles.save_state(state)
    if tweaks:
        profiles.refresh(follow=any(k in ("mode", "variant") for k, _ in tweaks))
    log(f"Perfil aplicado: {name}")


def cmd_tune(key: str, raw: str) -> None:
    profiles.set_tweak(key, parse_value(key, raw))
    log(f"{key} = {getattr(profiles.current_profile(), key)}")


def cmd_nudge(delta: float) -> None:
    cur = profiles.current_profile().darkness
    profiles.set_tweak("darkness", round(cur + delta, 2))
    log(f"escuro = {profiles.current_profile().darkness:+.2f}")


# ---------------------------------------------------------- horário (timer)


def _systemctl(*args: str) -> None:
    try:
        subprocess.run(["systemctl", "--user", *args], check=False, stderr=subprocess.DEVNULL)
    except FileNotFoundError:
        warn("systemctl não encontrado; rode `caelestia-mood tick` por conta própria")


def cmd_hora(arg: str) -> None:
    state = profiles.load_state()
    if arg == "agora":
        name = profiles.scheduled_name()
        profiles.apply_profile(name)
        log(f"Perfil pelo horário: {name}")
        return

    unit_dir = config_dir / "systemd/user"
    if arg == "on":
        unit_dir.mkdir(parents=True, exist_ok=True)
        (unit_dir / f"{TIMER_NAME}.service").write_text(
            "[Unit]\nDescription=Caelestia mood por horario\n\n"
            f"[Service]\nType=oneshot\nExecStart={sys.executable} -m caelestia.utils.mood tick\n"
        )
        (unit_dir / f"{TIMER_NAME}.timer").write_text(
            "[Unit]\nDescription=Caelestia mood por horario\n\n"
            "[Timer]\nOnBootSec=1min\nOnUnitActiveSec=10min\n\n[Install]\nWantedBy=timers.target\n"
        )
        state["schedule"] = True
        profiles.save_state(state)
        _systemctl("daemon-reload")
        _systemctl("enable", "--now", f"{TIMER_NAME}.timer")
        name = profiles.scheduled_name()
        if name in profiles.all_profiles() and name != profiles.current_name():
            profiles.apply_profile(name)
        log(f"Horário automático ligado (agora: {name}). Horários em cli.json -> profileSchedule")
    elif arg == "off":
        state["schedule"] = False
        profiles.save_state(state)
        _systemctl("disable", "--now", f"{TIMER_NAME}.timer")
        log("Horário automático desligado")
    else:
        raise ValueError("use: hora on | off | agora")


# ------------------------------------------------------------------- menu


def menu() -> None:
    profs = profiles.all_profiles()
    names = list(profs)
    cur = profiles.current_name()

    print("\x1b[1;36m  Caelestia — escolha seu clima\x1b[0m\n")
    for i, n in enumerate(names, 1):
        p = profs[n]
        mark = "\x1b[32m●\x1b[0m" if n == cur else " "
        print(f" {mark} \x1b[1m[{i:>2}]\x1b[0m {p.label:<16} \x1b[2m{p.description}\x1b[0m")
    p = profiles.current_profile()
    print(f"\n  \x1b[2matual: {describe(p)}\x1b[0m")
    print("\n  [número] aplicar   [e] mais/menos escuro   [s] saturação   [c] calor")
    print("  [h] horário automático   [r] zerar ajustes   [q] sair")

    try:
        ans = input("\n> ").strip().lower()
    except (KeyboardInterrupt, EOFError):
        print()
        return

    if ans in ("", "q"):
        return
    if ans.isdigit() and 1 <= int(ans) <= len(names):
        if run_refresh(lambda: profiles.apply_profile(names[int(ans) - 1])):
            log(f"Perfil aplicado: {names[int(ans) - 1]}  {current_swatches()}")
    elif ans in ("e", "s", "c"):
        key = {"e": "darkness", "s": "saturation", "c": "warmth"}[ans]
        raw = input(f"{key} (-1 a 1, atual {getattr(p, key):+.2f}): ").strip()
        if raw:
            run_refresh(lambda: cmd_tune(key, raw))
    elif ans == "h":
        run_refresh(lambda: cmd_hora("on"))
    elif ans == "r":
        run_refresh(profiles.reset_tweaks)
    else:
        warn("opção inválida")


# ------------------------------------------------------------------- main


def main(argv: list[str] | None = None) -> int:
    args = list(sys.argv[1:] if argv is None else argv)
    if not args:
        menu()
        return 0

    cmd, rest = args[0].lower(), args[1:]
    try:
        if cmd in ("-h", "--help", "help", "ajuda"):
            print(__doc__)
        elif cmd in ("list", "listar"):
            cmd_list()
        elif cmd == "status":
            cmd_status()
        elif cmd in ("set", "aplicar"):
            cmd_set(rest)
        elif cmd in ALIASES:
            if not rest:
                raise ValueError(f"faltou o valor: caelestia-mood {cmd} <valor>")
            cmd_tune(ALIASES[cmd], rest[0])
        elif cmd == "mais-escuro":
            cmd_nudge(0.1)
        elif cmd == "menos-escuro":
            cmd_nudge(-0.1)
        elif cmd == "reset":
            profiles.reset_tweaks()
            log("Ajustes zerados")
        elif cmd in ("hora", "horario", "horário"):
            cmd_hora(rest[0] if rest else "")
        elif cmd == "tick":
            name = profiles.tick()
            if name:
                info(f"perfil trocado para {name}")
        elif cmd in ("degrade", "degradê", "gradient"):
            from caelestia.utils import gradient

            gradient.cli(rest)
        elif cmd in profiles.all_profiles():  # atalho: caelestia-mood noturno
            cmd_set([cmd, *rest])
        else:
            raise ValueError(f'comando desconhecido: "{cmd}". Veja: caelestia-mood ajuda')
    except ValueError as e:
        error(e)
        return 1
    except Exception as e:
        error(f"falhou: {e}")
        return 1

    return 0


if __name__ == "__main__":
    sys.exit(main())
