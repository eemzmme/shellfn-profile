# shellcheck shell=bash
# Entry point for the small function set. Source this from ~/.bashrc.

SHELLFN_ROOT="${SHELLFN_ROOT:-$HOME/.shellfn}"
SHELLFN_CONFIG="${SHELLFN_CONFIG:-$SHELLFN_ROOT/config/functions.json}"
export SHELLFN_ROOT SHELLFN_CONFIG

if [ -r "$SHELLFN_ROOT/lib/config.sh" ]; then
    # shellcheck source=/dev/null
    . "$SHELLFN_ROOT/lib/config.sh"
fi

if [ -r "$SHELLFN_ROOT/lib/functions.sh" ]; then
    # shellcheck source=/dev/null
    . "$SHELLFN_ROOT/lib/functions.sh"
fi

alias ll='ls -alF'
