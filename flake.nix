{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
  };

  outputs = { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs ["x86_64-linux" "aarch64-linux"];
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          cronctl = pkgs.writeShellApplication {
            name = "cronctl";

            runtimeInputs = with pkgs; [
              systemd
              coreutils
            ];

            text = builtins.readFile ./cronctl.sh;
          };

          default = self.packages.${system}.cronctl;
        });
    };
}
