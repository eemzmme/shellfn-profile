# shellcheck shell=bash
# Resolves the JSON configuration used by the size helpers.

SHELLFN_ROOT="${SHELLFN_ROOT:-$HOME/.shellfn}"
SHELLFN_CONFIG="${SHELLFN_CONFIG:-$SHELLFN_ROOT/config/functions.json}"

shellfn_python() {
    if command -v python3 >/dev/null 2>&1; then
        printf 'python3\n'
    elif command -v python >/dev/null 2>&1; then
        printf 'python\n'
    else
        return 1
    fi
}

shellfn_config_value() {
    local key="${1:-}" fallback="${2:-}" file interpreter
    if [ -z "$key" ]; then
        printf 'shellfn_config_value: key required\n' >&2
        return 2
    fi
    file="$SHELLFN_CONFIG"
    if [ ! -f "$file" ]; then
        printf '%s\n' "$fallback"
        return 0
    fi
    interpreter="$(shellfn_python)" || { printf '%s\n' "$fallback"; return 0; }
    "$interpreter" - "$file" "$key" "$fallback" <<'PY'
import json
import sys

path, key, fallback = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    with open(path, encoding="utf-8") as handle:
        data = json.load(handle)
except (OSError, ValueError):
    print(fallback)
    raise SystemExit(0)

value = data.get(key, fallback)
if isinstance(value, (dict, list)):
    print(fallback)
else:
    print(value)
PY
}

shellfn_config_dump() {
    local file interpreter
    file="$SHELLFN_CONFIG"
    if [ ! -f "$file" ]; then
        printf 'shellfn_config_dump: missing %s\n' "$file" >&2
        return 1
    fi
    interpreter="$(shellfn_python)" || return 1
    "$interpreter" - "$file" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)
for key in sorted(data):
    print(f"{key}={data[key]}")
PY
}
