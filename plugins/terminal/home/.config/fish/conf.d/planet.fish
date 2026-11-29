status is-interactive; or return

function __planet_start
    set -l info (fastfetch -c ~/.config/fastfetch/planet-info.jsonc --format json 2>/dev/null | string collect)
    PLANET_INFO=$info python3 ~/.config/fastfetch/planet.py
    set -g __planet_skip_prompt 1
    set -g __planet_vivo 1
end

function __planet_stop
    set -e __planet_vivo
    set -l f $XDG_RUNTIME_DIR/planet-fetch/$fish_pid
    test -e $f; or return
    set -l pid (cat $f)
    rm -f $f
    kill $pid 2>/dev/null; or return
    for i in (seq 100)
        kill -0 $pid 2>/dev/null; or break
        sleep 0.005
    end
end

function __planet_on_preexec --on-event fish_preexec
    __planet_stop
end

function __planet_on_prompt --on-event fish_prompt
    if set -q __planet_skip_prompt
        set -e __planet_skip_prompt
        return
    end
    __planet_stop
end

function __planet_on_exit --on-event fish_exit
    __planet_stop
end

function __planet_on_winch --on-signal WINCH
    set -q __planet_vivo; or return
    status is-interactive; or return
    set -l agora (date +%s%N)
    set -g __planet_winch_em $agora
    sleep 0.15
    test "$__planet_winch_em" = "$agora"; or return
    __planet_stop
    printf '\e[H\e[2J\e[3J'
    __planet_start
    set -e __planet_skip_prompt
    printf '\n'
    commandline -f repaint
end

function fish_user_key_bindings
    bind ctrl-l '__planet_stop; commandline -f clear-screen'
end

function planeta --description 'Mostra o fetch animado de novo'
    __planet_stop
    __planet_start
end
