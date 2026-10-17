# Fetch animado (~/.config/fastfetch/planet.py): o planeta continua girando
# enquanto você digita e congela quando um comando roda (senão desenharia por
# cima da saída).
status is-interactive; or return

function __planet_start
    # fastfetch rodando direto do fish detecta shell/terminal certo
    set -l info (fastfetch -c ~/.config/fastfetch/planet-info.jsonc --format json 2>/dev/null | string collect)
    PLANET_INFO=$info python3 ~/.config/fastfetch/planet.py
    set -g __planet_skip_prompt 1
end

function __planet_stop
    set -l f $XDG_RUNTIME_DIR/planet-fetch/$fish_pid
    test -e $f; or return
    set -l pid (cat $f)
    rm -f $f
    kill $pid 2>/dev/null; or return
    # espera morrer, para não pintar um último quadro por cima do comando
    for i in (seq 100)
        kill -0 $pid 2>/dev/null; or break
        sleep 0.005
    end
end

function __planet_on_preexec --on-event fish_preexec
    __planet_stop
end

function __planet_on_prompt --on-event fish_prompt
    # o primeiro prompt depois do fetch não conta; Enter vazio para a animação
    if set -q __planet_skip_prompt
        set -e __planet_skip_prompt
        return
    end
    __planet_stop
end

function __planet_on_exit --on-event fish_exit
    __planet_stop
end

function fish_user_key_bindings
    bind ctrl-l '__planet_stop; commandline -f clear-screen'
end

function planeta --description 'Mostra o fetch animado de novo'
    __planet_stop
    __planet_start
end
