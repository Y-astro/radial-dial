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
        in
        {
          radial-dial = pkgs.rustPlatform.buildRustPackage {
            pname = "radial-dial";
            version = "0.1.0";

            src = ./.;

            cargoLock = {
              lockFile = ./Cargo.lock;
            };

            nativeBuildInputs = [ pkgs.pkg-config ];
            buildInputs = [ pkgs.libxkbcommon pkgs.wayland ];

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
