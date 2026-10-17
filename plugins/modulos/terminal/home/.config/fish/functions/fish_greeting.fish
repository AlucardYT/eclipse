function fish_greeting
    command -v fastfetch &> /dev/null; or return
    # Modo escolhido no Nexus (Plugins): planet | plain | off
    set -l mode planet
    test -r ~/.config/fastfetch/greeting-mode; and read mode < ~/.config/fastfetch/greeting-mode
    switch $mode
        case off
            return
        case plain
            fastfetch
        case '*'
            __planet_start
    end
end
