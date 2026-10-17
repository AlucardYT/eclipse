# O hook ~/.config/caelestia/hooks.d/starship muda esta variável universal
# quando o tema muda; todo fish aberto recebe o evento e redesenha o prompt
# com as cores novas, sem precisar apertar Enter.
status is-interactive; or return
function __caelestia_repaint --on-variable __caelestia_scheme_rev
    commandline -f repaint
end
