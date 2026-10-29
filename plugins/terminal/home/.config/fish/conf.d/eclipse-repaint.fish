# O hook ~/.config/eclipse/hooks.d/starship muda esta variável universal
# quando o tema muda; todo fish aberto recebe o evento e redesenha o prompt
# com as cores novas, sem precisar apertar Enter.
status is-interactive; or return
function __eclipse_repaint --on-variable __eclipse_scheme_rev
    commandline -f repaint
end
