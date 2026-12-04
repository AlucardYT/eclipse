set -l seen '__fish_seen_subcommand_from'
set -l has_opt '__fish_contains_opt'

set -l commands shell toggle scheme screenshot record clipboard emoji-picker wallpaper resizer install update
set -l not_seen "not $seen $commands"

complete -c eclipse -f

complete -c eclipse -s 'h' -l 'help' -d 'Show help'

complete -c eclipse -n $not_seen -a 'shell' -d 'Start the shell or message it'
complete -c eclipse -n $not_seen -a 'toggle' -d 'Toggle a special workspace'
complete -c eclipse -n $not_seen -a 'scheme' -d 'Manage the colour scheme'
complete -c eclipse -n $not_seen -a 'screenshot' -d 'Take a screenshot'
complete -c eclipse -n $not_seen -a 'record' -d 'Start a screen recording'
complete -c eclipse -n $not_seen -a 'clipboard' -d 'Open clipboard history'
complete -c eclipse -n $not_seen -a 'emoji' -d 'Emoji/glyph utilities'
complete -c eclipse -n $not_seen -a 'wallpaper' -d 'Manage the wallpaper'
complete -c eclipse -n $not_seen -a 'resizer' -d 'Window resizer'
complete -c eclipse -n $not_seen -a 'install' -d 'Install the Eclipse dotfiles'
complete -c eclipse -n $not_seen -a 'update' -d 'Update the Eclipse dotfiles'

set -l commands mpris drawers wallpaper notifs
set -l not_seen "$seen shell && not $seen $commands"
complete -c eclipse -n $not_seen -s 'd' -l 'daemon' -d 'Start the shell detached'
complete -c eclipse -n $not_seen -s 'r' -l 'restart' -d 'Kill and restart the shell'
complete -c eclipse -n $not_seen -s 's' -l 'show' -d 'Print all IPC commands'
complete -c eclipse -n $not_seen -s 'l' -l 'log' -d 'Print the shell log'
complete -c eclipse -n $not_seen -l 'log-rules' -d 'Log rules to apply'
complete -c eclipse -n $not_seen -a 'mpris' -d 'Mpris control'
complete -c eclipse -n $not_seen -a 'drawers' -d 'Toggle drawers'
complete -c eclipse -n $not_seen -a 'wallpaper' -d 'Wallpaper control (for internal use)'
complete -c eclipse -n $not_seen -a 'notifs' -d 'Notification control'

set -l commands getActive play pause playPause stop next previous list
set -l not_seen "$seen shell && $seen mpris && not $seen $commands"
complete -c eclipse -n $not_seen -a 'play' -d 'Play media'
complete -c eclipse -n $not_seen -a 'pause' -d 'Pause media'
complete -c eclipse -n $not_seen -a 'playPause' -d 'Play/pause media'
complete -c eclipse -n $not_seen -a 'next' -d 'Skip to next song'
complete -c eclipse -n $not_seen -a 'previous' -d 'Go to previous song'
complete -c eclipse -n $not_seen -a 'stop' -d 'Stop media'
complete -c eclipse -n $not_seen -a 'list' -d 'List media players'
complete -c eclipse -n $not_seen -a 'getActive' -d 'Get a property from the active MPRIS player'

set -l commands trackTitle trackArtist trackAlbum position length identity
set -l not_seen "$seen shell && $seen mpris && $seen getActive && not $seen $commands"
complete -c eclipse -n $not_seen -a 'trackTitle' -d 'Track title'
complete -c eclipse -n $not_seen -a 'trackArtist' -d 'Track artist'
complete -c eclipse -n $not_seen -a 'trackAlbum' -d 'Track album'
complete -c eclipse -n $not_seen -a 'position' -d 'Track position'
complete -c eclipse -n $not_seen -a 'length' -d 'Track length'
complete -c eclipse -n $not_seen -a 'identity' -d 'Player identity'

set -l commands list toggle
set -l not_seen "$seen shell && $seen drawers && not $seen $commands"
complete -c eclipse -n $not_seen -a 'list' -d 'List togglable drawers'
complete -c eclipse -n $not_seen -a 'toggle' -d 'Toggle a drawer'

set -l commands (eclipse shell drawers list 2> /dev/null)
complete -c eclipse -n "$seen shell && $seen drawers && $seen toggle && not $seen $commands" -a "$commands" -d 'drawer'

set -l commands list get set
set -l not_seen "$seen shell && $seen wallpaper && not $seen $commands"
complete -c eclipse -n $not_seen -a 'list' -d 'List wallpapers'
complete -c eclipse -n $not_seen -a 'get' -d 'Get current wallpaper path'
complete -c eclipse -n $not_seen -a 'set' -d 'Change wallpaper'
complete -c eclipse -n "$seen shell && $seen wallpaper && $seen set" -F

complete -c eclipse -n "$seen shell && $seen notifs && not $seen clear" -a 'clear' -d 'Clear popup notifications'

set -l commands communication music specialws sysmon todo
complete -c eclipse -n "$seen toggle && not $seen drawers && not $seen $commands" -a "$commands" -d 'toggle'

set -l commands list get set save remove palettes preview
set -l not_seen "$seen scheme && not $seen $commands"
complete -c eclipse -n $not_seen -a 'list' -d 'List available schemes'
complete -c eclipse -n $not_seen -a 'get' -d 'Get scheme properties'
complete -c eclipse -n $not_seen -a 'set' -d 'Set the current scheme'
complete -c eclipse -n $not_seen -a 'save' -d 'Create or update a custom palette'
complete -c eclipse -n $not_seen -a 'remove' -d 'Delete a custom palette'
complete -c eclipse -n $not_seen -a 'palettes' -d 'List custom palettes'
complete -c eclipse -n $not_seen -a 'preview' -d 'Preview a palette'

complete -c eclipse -n "$seen scheme && $seen list" -s 'n' -l 'names' -d 'List scheme names'
complete -c eclipse -n "$seen scheme && $seen list" -s 'f' -l 'flavours' -d 'List scheme flavours'
complete -c eclipse -n "$seen scheme && $seen list" -s 'm' -l 'modes' -d 'List scheme modes'
complete -c eclipse -n "$seen scheme && $seen list" -s 'v' -l 'variants' -d 'List scheme variants'

complete -c eclipse -n "$seen scheme && $seen get" -s 'n' -l 'name' -d 'Get scheme name'
complete -c eclipse -n "$seen scheme && $seen get" -s 'f' -l 'flavour' -d 'Get scheme flavour'
complete -c eclipse -n "$seen scheme && $seen get" -s 'm' -l 'mode' -d 'Get scheme mode'
complete -c eclipse -n "$seen scheme && $seen get" -s 'v' -l 'variant' -d 'Get scheme variant'

complete -c eclipse -n "$seen scheme && $seen set" -l 'notify' -d 'Send a notification on error'
complete -c eclipse -n "$seen scheme && $seen set" -s 'r' -l 'random' -d 'Switch to a random scheme'
complete -c eclipse -n "$seen scheme && $seen set" -s 'n' -l 'name' -d 'Set scheme name' -a "$(eclipse scheme list -n)" -r
complete -c eclipse -n "$seen scheme && $seen set" -s 'f' -l 'flavour' -d 'Set scheme flavour' -a "$(eclipse scheme list -f)" -r
complete -c eclipse -n "$seen scheme && $seen set" -s 'm' -l 'mode' -d 'Set scheme mode' -a "$(eclipse scheme list -m)" -r
complete -c eclipse -n "$seen scheme && $seen set" -s 'v' -l 'variant' -d 'Set scheme variant' -a "$(eclipse scheme list -v)" -r

complete -c eclipse -n "$seen screenshot" -s 'r' -l 'region' -d 'Capture region'
complete -c eclipse -n "$seen screenshot" -s 'f' -l 'freeze' -d 'Freeze while selecting region'
complete -c eclipse -n "$seen screenshot" -s 'c' -l 'copy' -l 'clipboard' -d 'Copy to clipboard without opening an app'
complete -c eclipse -n "$seen screenshot" -s 's' -l 'save' -d 'Save to disk without opening an app'
complete -c eclipse -n "$seen screenshot" -s 'e' -l 'edit' -l 'open' -d 'Open in editor application'
complete -c eclipse -n "$seen screenshot" -s 'n' -l 'notify' -d 'Show interactive notification'
complete -c eclipse -n "$seen screenshot" -s 'a' -l 'app' -d 'Application to open screenshot with' -r
complete -c eclipse -n "$seen screenshot" -l 'action' -d 'Action to perform on screenshot' -a 'edit open save copy clipboard notify' -r

complete -c eclipse -n "$seen record" -s 'r' -l 'region' -d 'Capture region'
complete -c eclipse -n "$seen record" -s 's' -l 'sound' -d 'Capture sound'
complete -c eclipse -n "$seen record" -s 'c' -l 'clipboard' -d 'Copy recording path to clipboard'
complete -c eclipse -n "$seen record" -s 'f' -l 'fps' -d 'Recording frame rate'

complete -c eclipse -n "$seen clipboard" -s 'd' -l 'delete' -d 'Delete from cliboard history'

complete -c eclipse -n "$seen wallpaper" -s 'p' -l 'print' -d 'Print the scheme for a wallpaper' -rF
complete -c eclipse -n "$seen wallpaper" -s 'r' -l 'random' -d 'Switch to a random wallpaper' -rF
complete -c eclipse -n "$seen wallpaper" -s 'f' -l 'file' -d 'The file to switch to' -rF
complete -c eclipse -n "$seen wallpaper" -s 'n' -l 'no-filter' -d 'Do not filter by size'
complete -c eclipse -n "$seen wallpaper" -s 't' -l 'threshold' -d 'The threshold to filter by' -r
complete -c eclipse -n "$seen wallpaper" -s 'N' -l 'no-smart' -d 'Disable smart mode switching'

complete -c eclipse -n "$seen emoji" -s 'p' -l 'picker' -d 'Open emoji/glyph picker'
complete -c eclipse -n "$seen emoji" -s 'f' -l 'fetch' -d 'Fetch emoji/glyph data from remote'

complete -c eclipse -n "$seen resizer" -s 'd' -l 'daemon' -d 'Start in daemon mode'
complete -c eclipse -n "$seen resizer" -a 'pip' -d 'Quick pip mode'
complete -c eclipse -n "$seen resizer" -a 'active' -d 'Select the active window'

complete -c eclipse -n "$seen install" -l 'aur-helper' -d 'The AUR helper to use' -a 'yay paru' -r
complete -c eclipse -n "$seen install" -l 'enable-components' -d 'List of components to enable' -r
complete -c eclipse -n "$seen install" -l 'disable-components' -d 'List of components to disable' -r
complete -c eclipse -n "$seen install" -l 'noconfirm' -d 'Use defaults for all prompts'

complete -c eclipse -n "$seen update" -l 'aur-helper' -d 'The AUR helper to use' -a 'yay paru' -r
complete -c eclipse -n "$seen update" -l 'noconfirm' -d 'Use defaults for all prompts'
