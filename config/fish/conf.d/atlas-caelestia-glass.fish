function __atlas_caelestia_glass_event --on-event fish_preexec
    if test (count $argv) -eq 0
        return
    end

    set -l command_text (string trim -- "$argv[1]")
    set -l words (string split -n ' ' -- "$command_text")

    if test (count $words) -eq 0
        return
    end

    set -l subcommand ""

    if test "$words[1]" = atlas
        if test (count $words) -ge 2
            set subcommand "$words[2]"
        end
    else
        set subcommand "$words[1]"
    end

    set -l helper "$HOME/.local/bin/atlas-caelestia-glass.py"

    switch $subcommand
        case limpo
            python3 "$helper" apply
        case stop
            python3 "$helper" restore
    end
end
