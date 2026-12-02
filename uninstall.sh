#!/usr/bin/env bash
# Uninstall Radial Dial for the current user.
# Author: Y-astro (https://github.com/Y-astro)
set -euo pipefail

unit_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

if command -v systemctl >/dev/null && systemctl --user show-environment >/dev/null 2>&1; then
    if [[ -f "$unit_dir/radial-dial.service" ]]; then
        systemctl --user disable --now radial-dial.service
    fi
    rm -f -- "$unit_dir/radial-dial.service"
    systemctl --user daemon-reload
else
    rm -f -- "$unit_dir/radial-dial.service"
fi

rm -f -- "$HOME/.local/bin/radial-dial"
printf '%s\n' 'Uninstalled. Saved layouts are in ~/.config/radialMenu/.'
