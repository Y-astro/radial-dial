#!/usr/bin/env bash
# Install Radial Dial for the current user.
set -euo pipefail

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
bin_dir="$HOME/.local/bin"
unit_dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
binary="$script_dir/radial-dial"

if [[ ! -x "$binary" ]]; then
    cargo build --manifest-path "$script_dir/Cargo.toml" --target-dir "$script_dir/target" \
        --locked --release --bin radial-dial
    binary="$script_dir/target/release/radial-dial"
fi

install -Dm755 "$binary" "$bin_dir/radial-dial"
install -Dm644 "$script_dir/radial-dial.service" "$unit_dir/radial-dial.service"

if command -v systemctl >/dev/null && systemctl --user daemon-reload 2>/dev/null; then
    printf '%s\n' 'Installed. See the README for service and Hyprland startup options.'
else
    printf '%s\n' 'Installed. Start ~/.local/bin/radial-dial directly from your Hyprland session.'
fi
