#!/usr/bin/env bash
# Compila todos os .qml do shell numa instância separada do quickshell (qs -p),
# sem mexer na sessão: os atalhos globais viram stub e nada é instanciado.
#   ferramentas/testar-qml.sh            → usa o plugin instalado no sistema
#   ferramentas/testar-qml.sh --build    → usa o plugin de build/qml (cmake --build build)
set -euo pipefail

raiz=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/eclipse-qmltest.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

cp -r "$raiz/shell" "$tmp/shell"
# o shell.qml de verdade também é compilado (só compilado, não criado)
cp "$tmp/shell/shell.qml" "$tmp/shell/ShellOriginal.qml"
cat > "$tmp/shell/components/misc/CustomShortcut.qml" <<'EOF'
import QtQuick

QtObject {
    property string name
    property string description
    property string appid
    signal pressed
    signal released
}
EOF

python3 - "$tmp/shell" <<'EOF'
import json, os, re, sys
os.chdir(sys.argv[1])
arquivos, pastas = [], set()
for d, _, ff in os.walk('.'):
    if 'assets' in d:
        continue
    for f in ff:
        if f.endswith('.qml') and not (d == '.' and f == 'shell.qml'):
            arquivos.append(os.path.relpath(os.path.join(d, f)))
            if d != '.':
                pastas.add(os.path.relpath(d))
imports = '\n'.join(f'import qs.{p.replace("/", ".")} as M{i}'
                    for i, p in enumerate(sorted(pastas)) if re.fullmatch(r'[A-Za-z0-9_/]+', p))
open('shell.qml', 'w').write(f'''import Quickshell
import QtQuick
{imports}

ShellRoot {{
    Component.onCompleted: {{
        const arquivos = {json.dumps(sorted(arquivos))};
        let erros = 0;
        for (const f of arquivos) {{
            const c = Qt.createComponent(Qt.resolvedUrl(f));
            if (c.status === Component.Error) {{
                console.warn("ERRO " + f + ": " + c.errorString());
                erros++;
            }}
        }}
        console.warn("TOTAL " + arquivos.length + " ERROS " + erros);
        Qt.quit();
    }}
}}
''')
EOF

if [[ ${1:-} == --build ]]; then
    export QML_IMPORT_PATH="$raiz/build/qml${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
fi

# o Qt.quit() não encerra o qs: espera a linha TOTAL e mata (antes ficava
# preso até o timeout de 120 s)
log="$tmp/saida.log"
qs -p "$tmp/shell" >"$log" 2>&1 &
pid=$!
for ((i = 0; i < 1200; i++)); do
    grep -qE 'TOTAL [0-9]+ ERROS' "$log" && break
    kill -0 "$pid" 2>/dev/null || break
    sleep 0.25
done
kill "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
saida=$(cat "$log")
grep -E 'ERRO |ERROR' <<<"$saida" | sed 's/.*WARN[^:]*: *//' || true
total=$(grep -oE 'TOTAL [0-9]+ ERROS [0-9]+' <<<"$saida" || true)
if [[ -z $total ]]; then
    echo "O shell de teste nem carregou." >&2
    exit 1
fi
echo "$total"
[[ $total == *"ERROS 0" ]]
