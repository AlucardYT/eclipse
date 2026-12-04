#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d "${XDG_RUNTIME_DIR:-/tmp}/eclipse-qmltest.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

cp -r "$root/shell" "$tmp/shell"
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
files, dirs = [], set()
for d, _, ff in os.walk('.'):
    if 'assets' in d:
        continue
    for f in ff:
        if f.endswith('.qml') and not (d == '.' and f == 'shell.qml'):
            files.append(os.path.relpath(os.path.join(d, f)))
            if d != '.':
                dirs.add(os.path.relpath(d))
imports = '\n'.join(f'import qs.{p.replace("/", ".")} as M{i}'
                    for i, p in enumerate(sorted(dirs)) if re.fullmatch(r'[A-Za-z0-9_/]+', p))
open('shell.qml', 'w').write(f'''import Quickshell
import QtQuick
{imports}

ShellRoot {{
    Component.onCompleted: {{
        const files = {json.dumps(sorted(files))};
        let errors = 0;
        for (const f of files) {{
            const c = Qt.createComponent(Qt.resolvedUrl(f));
            if (c.status === Component.Error) {{
                console.warn("ERROR " + f + ": " + c.errorString());
                errors++;
            }}
        }}
        console.warn("TOTAL " + files.length + " ERRORS " + errors);
        Qt.quit();
    }}
}}
''')
EOF

if [[ ${1:-} == --build ]]; then
    export QML_IMPORT_PATH="$root/build/qml${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
fi

log="$tmp/out.log"
qs -p "$tmp/shell" >"$log" 2>&1 &
pid=$!
for ((i = 0; i < 1200; i++)); do
    grep -qE 'TOTAL [0-9]+ ERRORS' "$log" && break
    kill -0 "$pid" 2>/dev/null || break
    sleep 0.25
done
kill "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
out=$(cat "$log")
grep -E 'ERROR' <<<"$out" | grep -vE 'TOTAL [0-9]+ ERRORS' | sed 's/.*WARN[^:]*: *//' || true
total=$(grep -oE 'TOTAL [0-9]+ ERRORS [0-9]+' <<<"$out" || true)
if [[ -z $total ]]; then
    echo "The test shell didn't load." >&2
    exit 1
fi
echo "$total"
features_ok=0
python3 "$root/tools/check-features.py" || features_ok=1
[[ $total == *"ERRORS 0" && $features_ok == 0 ]]
