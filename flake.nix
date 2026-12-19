{
  description = "A flake to build papyrus-compiler package for nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = inputs:
    let
      tag = "2026.03.15";
    in
    {
      packages = builtins.mapAttrs (system: pkgs: {
        default = pkgs.stdenv.mkDerivation {
          pname = "papyrus-compiler";
          version = tag;

          src = pkgs.fetchFromGitHub {
            owner = "russo-2025";
            repo = "papyrus-compiler";
            rev = tag;
            hash = "sha256-117aL+ng8ZLWdoSCzyh53MYaSgU3IoX3iC0/oak5H94=";
            fetchSubmodules = true;
          };

          nativeBuildInputs = with pkgs; [ vlang git ];

          buildPhase = ''
            export HOME=$TMP
            echo "Patching sys_info.v with commit hash @VMODHASH"
            sed -i "s/@VMODHASH/\"${inputs.self.rev or "unknown"}\"/" modules/papyrus/util/sys_info.v
            v -prod -g -gc none -o "bin/papyrus-compiler" compiler.v
          '';

          installPhase = ''
            mkdir -p $out/bin/
            cp ./bin/papyrus-compiler $out/bin/
          '';
        };
      }) inputs.nixpkgs.legacyPackages;
    };
}
