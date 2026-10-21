function fish_greeting
    command -v fastfetch &> /dev/null; or return
    # Modo escolhido no Nexus (Plugins): planet | plain | off
    set -l mode planet
    test -r ~/.config/fastfetch/greeting-mode; and read mode < ~/.config/fastfetch/greeting-mode
    # terminal estreito (o do Elo no celular, janelas pequenas): fetch compacto, sem o planeta
    if set -q ELO_TERMINAL; or test "$COLUMNS" -lt 60
        test "$mode" = off; or fastfetch -c ~/.config/fastfetch/mini.jsonc
        return
    end
    switch $mode
        case off
            return
        case plain
            fastfetch
        case '*'
            __planet_start
    end
end
