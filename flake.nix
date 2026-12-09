{
  description = "Radial Dial - a native Wayland radial menu for Hyprland";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};

          # The renderer tests need a text font (DejaVu Sans) and the Material
          # Symbols icon font. The sandbox has neither, and fontdb only looks
          # at the directories listed in the fontconfig config, so point it at
          # these two.
          testFonts = [ pkgs.dejavu_fonts pkgs.material-symbols ];
          testFontsConf = pkgs.writeText "fonts.conf" ''
            <?xml version="1.0"?>
            <fontconfig>
              <dir>${pkgs.dejavu_fonts}/share/fonts</dir>
              <dir>${pkgs.material-symbols}/share/fonts</dir>
            </fontconfig>
          '';
        in
        {
          radial-dial = pkgs.rustPlatform.buildRustPackage {
            pname = "radial-dial";
            version = "0.1.1";

            src = ./.;

            cargoLock = {
              lockFile = ./Cargo.lock;
            };

            nativeBuildInputs = [ pkgs.pkg-config ] ++ testFonts;
            buildInputs = [ pkgs.libxkbcommon pkgs.wayland ];

            # The sandbox has no fonts and no usable HOME, which breaks the
            # rendering tests and the ones that expand "~".
            preCheck = ''
              export HOME="$TMPDIR/home"
              mkdir -p "$HOME"
              export FONTCONFIG_FILE="${testFontsConf}"
            '';

            meta = with pkgs.lib; {
              description = "Standalone native Wayland radial dial menu for Hyprland";
              homepage = "https://github.com/Y-astro/radial-dial";
              license = licenses.mit;
              platforms = platforms.linux;
              mainProgram = "radial-dial";
            };
          };

          default = self.packages.${system}.radial-dial;
        });

      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            inputsFrom = [ self.packages.${system}.radial-dial ];
            packages = with pkgs; [ cargo rustc rustfmt clippy rust-analyzer ];
          };
        });
    };
}
