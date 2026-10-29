# Eclipse

Shell para Hyprland feito em [Quickshell](https://quickshell.org), com instalador gráfico e plugins.

O Eclipse nasceu como fork do [Caelestia](https://github.com/caelestia-dots/shell) (soramanew e colaboradores), passando pelo [Midnight](https://github.com/dim-ghub/midnight-shell) (dim-ghub e colaboradores), que hoje não é mais mantido. A partir da base `midnight-shell r3277.4bf39b4` / `midnight-cli r768.17010c4` ele segue sozinho, sem acompanhar nenhum dos dois. Licença GPL-3.0, como os originais.

## Estrutura

| Pasta | O que tem |
|---|---|
| `shell/` | o shell em QML (vai para `~/.config/quickshell/…`) |
| `plugin/`, `extras/`, `CMakeLists.txt` | plugin C++ do QML (`/usr/lib/qt6/qml/…`) e o helper `version` |
| `cli/` | a CLI em Python (wallpaper, esquema de cores, gravação, IPC…) |
| `plugins/` | os extras do sistema (cores, hooks, terminal, cursor, RGB…) e o instalador antigo por módulos |
| `instalador/` | app GTK (atualizações) |
| `pkg/PKGBUILD` | pacote `eclipse-git` com o plugin + CLI |
| `ferramentas/` | scripts de desenvolvimento |

## Compilar

```bash
cd pkg && makepkg -si          # pacote eclipse-git (substitui midnight-shell-git e midnight-cli-git)
```

Para desenvolver sem instalar:

```bash
cmake -B build -G Ninja -DENABLE_MODULES="extras;plugin" && cmake --build build
ferramentas/testar-qml.sh --build   # compila todos os .qml do shell contra o plugin de build/
```
