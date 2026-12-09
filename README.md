# Radial Dial

Radial Dial is a Rust radial menu for Hyprland. Open it at your cursor to switch windows, launch apps, or reach folders. The dial adapts to the desktop, terminals, browsers, editors, media players, and file managers.

![The default Radial Dial on a plain desktop](https://raw.githubusercontent.com/Y-astro/radial-dial/f857f5265f98eef976d9c962b8d5b71e5bfdb23e/default-dial.png)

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

- Click a slice to select it or open its sub-ring.
- Use the arrow keys to highlight a slice, then Enter or Space to select it. Number keys select the numbered slices.
- Press Escape to back out or close the dial. With the `Super+Tab` binding, you can also hold the keys, move toward a slice, and release to select it.
- Drag slices to reorder them. Right-click a slice to open the customizer.

![The Active Apps sub-ring expanded around the main dial](https://raw.githubusercontent.com/Y-astro/radial-dial/f857f5265f98eef976d9c962b8d5b71e5bfdb23e/active-apps.png)

## Configuration

Layouts and folder shortcuts are saved in `~/.config/radialMenu/config.json`. The customizer writes this file when you save a change. Set `RADIAL_CONFIG_PATH` in the daemon's environment to use another file.

Existing layouts keep their saved slices. Missing fields use the built-in defaults. The terminal layout uses the historical `kittySlices` key even when the focused terminal is a different app.

Application actions use the corresponding installed tools. Browser and editor shortcuts use `wtype`, media controls use `playerctl`, and volume uses `wpctl` or `pactl`. File Jump can also copy files from the Wayland clipboard into a target folder when `wl-paste` is installed. It skips existing names.

Quickshell actions and the Dolphin file converter are available through the customizer. The converter's tools depend on the target format. The browser tab-sync extension is experimental and requires separate setup. The core installer installs the dial and service.

## Development

```bash
cargo test --locked
```

[MIT license](LICENSE)
