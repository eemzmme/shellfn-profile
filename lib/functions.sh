# shellcheck shell=bash
# Directory, navigation and file-size helpers for the interactive shell.

if ! command -v shellfn_config_value >/dev/null 2>&1; then
    shellfn_config_value() { printf '%s\n' "${2:-}"; }
fi

if ! command -v shellfn_python >/dev/null 2>&1; then
    shellfn_python() { command -v python3 || command -v python; }
fi

mkd() {
    if [ "$#" -eq 0 ]; then
        printf 'usage: mkd <dir> [dir...]\n' >&2
        return 2
    fi
    local target
    for target in "$@"; do
        if [ -e "$target" ] && [ ! -d "$target" ]; then
            printf 'mkd: %s exists and is not a directory\n' "$target" >&2
            return 1
        fi
        mkdir -p -- "$target" || return 1
    done
    cd -- "$1" || return 1
}

cdd() {
    local target="${1:-$HOME}"
    if [ -d "$target" ]; then
        cd -- "$target" || return 1
        return 0
    fi
    if [ "$(shellfn_config_value cdd_fallback home)" = "home" ]; then
        cd -- "$HOME" || return 1
        printf 'cdd: %s not found, moved to %s\n' "$target" "$PWD" >&2
        return 0
    fi
    printf 'cdd: no such directory: %s\n' "$target" >&2
    return 1
}

fsize() {
    if [ "$#" -ne 1 ]; then
        printf 'usage: fsize <file>\n' >&2
        return 2
    fi
    if [ ! -f "$1" ]; then
        printf 'fsize: not a regular file: %s\n' "$1" >&2
        return 1
    fi
    wc -c < "$1" | tr -d ' '
}

fsize_h() {
    if [ "$#" -ne 1 ]; then
        printf 'usage: fsize_h <file>\n' >&2
        return 2
    fi
    if [ ! -f "$1" ]; then
        printf 'fsize_h: not a regular file: %s\n' "$1" >&2
        return 1
    fi
    wc -c < "$1" | awk '{ split("B KB MB GB", unit, " "); i = 1; while ($1 >= 1024 && i < 4) { $1 /= 1024; i++ } printf "%.1f%s\n", $1, unit[i] }'
}

check_limit() {
    if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
        printf 'usage: check_limit <file> [limit]\n' >&2
        return 2
    fi
    local file="$1" limit size
    if [ "$#" -eq 2 ]; then
        limit="$2"
    else
        limit="$(shellfn_config_value size_warn_bytes 65536)"
    fi
    case "$limit" in
        ''|*[!0-9]*)
            printf 'check_limit: limit must be an integer\n' >&2
            return 2
            ;;
    esac
    size="$(fsize "$file")" || return 1
    if [ "$size" -gt "$limit" ]; then
        printf 'check_limit: %s is %s bytes (limit %s)\n' "$file" "$size" "$limit" >&2
        return 1
    fi
    printf '%s\n' "$size"
}

payload_size() {
    if [ "$#" -ne 1 ]; then
        printf 'usage: payload_size <payload.json>\n' >&2
        return 2
    fi
    local file="$1" interpreter
    if [ ! -f "$file" ]; then
        printf 'payload_size: not a file: %s\n' "$file" >&2
        return 1
    fi
    interpreter="$(shellfn_python)" || return 1
    "$interpreter" - "$file" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)
print(len(json.dumps(data, separators=(",", ":")).encode("utf-8")))
PY
}

payload_guard() {
    if [ "$#" -ne 1 ]; then
        printf 'usage: payload_guard <payload.json>\n' >&2
        return 2
    fi
    local limit size
    limit="$(shellfn_config_value max_payload_bytes 8192)"
    size="$(payload_size "$1")" || return 1
    if [ "$size" -gt "$limit" ]; then
        printf 'payload_guard: %s bytes exceeds limit %s\n' "$size" "$limit" >&2
        return 1
    fi
    printf '%s\n' "$size"
}
