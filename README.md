# Radial Dial

Radial Dial is a native Wayland radial menu daemon for Hyprland written in Rust (`tiny-skia` + Wayland layer-shell). Toggle it at your cursor to switch windows, jump to folders, control media, manage clipboard history, or run context-specific actions for terminals, browsers, editors, media players, and file managers.

![The default Radial Dial on a plain desktop](https://raw.githubusercontent.com/Y-astro/radial-dial/f857f5265f98eef976d9c962b8d5b71e5bfdb23e/default-dial.png)

## Features

- **Context-aware main ring**: Automatically adapts slices to the focused Hyprland window across six contexts — **Desktop (`default`)**, **Terminal** (`kitty`, `konsole`, `alacritty`, `foot`), **Browser** (Firefox, Zen, Brave, Chrome/Chromium, Vivaldi, LibreWolf, etc.), **Code** (`code`, `cursor`, `antigravity`, `vscodium`, `nvim`), **Media** (`mpv`, `spotify`, `vlc`, and Picture-in-Picture windows), and **File Manager** (`loaf`, `dolphin`, `nautilus`, `thunar`, `nemo`, `pcmanfm`, `caja`, `krusader`, `doublecmd`, `spacefm`).
- **Expandable sub-rings**:
  - **Active Apps**: Lists open Hyprland windows across workspaces and focuses the selected window.
  - **File Jump**: Opens pinned folders in your default file manager (`xdg-open`), auto-mounts unmounted drives via `udisksctl`/`lsblk`, lets you browse and pin new targets, and copies any copied files on the Wayland clipboard (`wl-paste`) into the destination folder (skipping existing names).
  - **Clipboard**: Lists recent `cliphist` items and pastes the chosen entry.
  - **Audio Sink**: Switches default PipeWire/WirePlumber audio outputs via `wpctl`.
  - **Scratchpad**: Moves the active window to `special:special` or fans out windows currently in special workspaces.
  - **Browser Tabs**: Lists open browser tabs via the optional `radial-tabs-host` native messaging host (with Gecko/Chromium session-store fallback).
  - **File Converter**: Converts or merges selected files (PDF, images, media, documents) from supported file managers.
- **In-menu customizer & drag reordering**: Drag slices or sub-ring items to reorder them, or right-click a slice to open the customizer card to add, replace, or remove actions and custom folder targets.

## Get started

Use a Linux Wayland session running Hyprland. The shortcuts below use Hyprland's Lua configuration. The packaged binary targets x86-64 Linux with a Debian 12 userspace baseline and `libxkbcommon`. The dial was tested with Hyprland 0.57.2. Install [Material Symbols Rounded](https://fonts.google.com/icons) for menu icons and `xdg-utils` to open folders with your default file manager.

Download the Linux x86-64 archive and `SHA256SUMS` from [Releases](https://github.com/Y-astro/radial-dial/releases/latest). In the download directory, check the archive with `sha256sum -c SHA256SUMS`, extract it, and run `./install.sh` inside the extracted directory.

To build from source, install Rust 1.89 or newer, a C compiler, `pkg-config`, and the `libxkbcommon` development headers. Clone the repository and run the installer.

```bash
git clone https://github.com/Y-astro/radial-dial.git
cd radial-dial
./install.sh
```

If your session manager starts `graphical-session.target` and imports the Wayland environment into systemd, enable the installed user service.

```bash
systemctl --user enable --now radial-dial.service
```

For a Hyprland session you start yourself, run `~/.local/bin/radial-dial` from that session. To start it at login, add this to your Hyprland Lua configuration.

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("~/.local/bin/radial-dial")
end)
```

Add this binding to your Hyprland Lua configuration.

```lua
hl.bind("SUPER + Tab", hl.dsp.exec_cmd("~/.local/bin/radial-dial toggle"))
```

`radial-dial open`, `close`, and `toggle` are also available from the command line. Run `./uninstall.sh` from the source or release directory to remove the installed daemon and service. Saved layouts stay in `~/.config/radialMenu/`. Stop a manually launched daemon with Ctrl+C before uninstalling it. When upgrading a running user service, restart it with `systemctl --user restart radial-dial.service`.

### NixOS

The flake builds the `radial-dial` and `radial-tabs-host` binaries.

Run it directly:

```bash
nix run github:Y-astro/radial-dial
```

Build it:

```bash
nix build github:Y-astro/radial-dial
./result/bin/radial-dial --help
```

Add it to a NixOS configuration:

```nix
# flake.nix
{
  inputs.radial-dial.url = "github:Y-astro/radial-dial";

  outputs = { nixpkgs, radial-dial, ... }: {
    nixosConfigurations.<host> = nixpkgs.lib.nixosSystem {
      modules = [
        ({ pkgs, ... }: {
          # Set this to your machine's platform, e.g. "aarch64-linux".
          nixpkgs.hostPlatform = "x86_64-linux";

          environment.systemPackages = [
            radial-dial.packages.${pkgs.stdenv.hostPlatform.system}.default
          ];
        })
      ];
    };
  };
}
```

`nixosSystem` needs to know the target platform. Setting `nixpkgs.hostPlatform` in a
module is the way to do that. If your configuration already imports a hardware
configuration (for example from `nixos-hardware`), it sets `nixpkgs.hostPlatform`
for you, so you can leave that line out and only add the `environment.systemPackages`
entry.

Start it from your Hyprland Lua configuration using the Nix store path:

```lua
hl.on("hyprland.start", function()
    hl.exec_cmd("radial-dial")
end)
```

```lua
hl.bind("SUPER + Tab", hl.dsp.exec_cmd("radial-dial toggle"))
```

If you use a systemd user service on NixOS, point `ExecStart` at the package binary (for example `ExecStart=%h/.nix-profile/bin/radial-dial` or the absolute store path) instead of `%h/.local/bin/radial-dial`.

For development:

```bash
nix develop
cargo build --release
```

## Controls

- Click a slice to run its action or open its sub-ring.
- Hold the `Super+Tab` (or `Super+Grave`) binding, move toward a slice, and release the modifier to flick-select it without clicking.
- Scroll the mouse wheel over a volume or brightness slice to adjust it in steps, or over an open sub-ring to cycle items.
- Use the arrow keys to highlight a slice and `Enter` or `Space` to activate it; number keys trigger numbered slices directly.
- Press `Escape` to step back out of a sub-ring or close the dial.
- Drag slices to reorder them, or right-click a slice to open the customizer.

![The Active Apps sub-ring expanded around the main dial](https://raw.githubusercontent.com/Y-astro/radial-dial/f857f5265f98eef976d9c962b8d5b71e5bfdb23e/active-apps.png)

## Configuration

Layouts and folder shortcuts are saved in `~/.config/radialMenu/config.json`. Saving in the customizer or drag-reordering writes this file automatically. Set `RADIAL_CONFIG_PATH` in the daemon's environment to use a different config path.

Existing layouts keep their saved slices, and missing fields fall back to built-in defaults (`kittySlices` is kept for terminal context layouts, and `filemanagerSlices` accepts legacy `dolphinSlices` entries).

Action commands invoke standard desktop/Wayland tools when installed:
- **File opening & terminal CWD**: `xdg-open` (falling back to `dolphin`, `nautilus`, or `thunar`), `wl-paste`, and `udisksctl` + `lsblk`.
- **Input, media, & system controls**: `wtype` (browser/editor keybindings and paste), `playerctl`, `wpctl`/`pactl`, `brightnessctl`, `cliphist`, `grim` + `slurp` + `tesseract` (snip/OCR), and `wf-recorder`.
- **File Manager tools**: Context detection, `Terminal Here`, `Copy Path`, `New Folder`, and `File Converter` are available in the customizer.
- **Browser tab sync**: The native messaging host (`radial-tabs-host`) and WebExtension under `extension/` are installed for Firefox/Zen/Chrome/Brave; `install.sh` also installs a `radial-nuke` failsafe script to `~/.local/bin/radial-nuke`.

## Development

```bash
cargo test --locked
```

[MIT license](LICENSE)
