{
  description = "WezTerm flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    wezterm-source.url = "github:wezterm/wezterm?dir=nix";
  };

  outputs = { self, nixpkgs, wezterm-source }:
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
    };

    deps = with pkgs; [
      fantasque-sans-mono
        libglvnd
    ];

    smart-splits-plugin = pkgs.fetchFromGitHub {
      owner = "smart-splits-nvim";
      repo = "backend-wezterm";
      rev = "ae840db696791f638c190c3e0534d2ddfcd5e6a7";
      hash = "sha256-fFbrAlu5aAAhvRzs6F8pbTF8WlPh8znapQmSLZj+1hM=";
      leaveDotGit = true;
    };

    in {
      packages.${system} = {
        default = pkgs.symlinkJoin {
          name = "wezterm-with-deps";
          paths = [
            wezterm-source.packages.${system}.default
          ] ++ deps;
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            mkdir -p $out/share/wezterm
            cp ${./wezterm.lua} $out/share/wezterm/wezterm.lua


            substituteInPlace $out/share/wezterm/wezterm.lua \
              --replace-fail '@smart_splits_plugin@' '${smart-splits-plugin}'

            wrapProgram $out/bin/wezterm \
              --set WEZTERM_CONFIG_FILE $out/share/wezterm/wezterm.lua
            wrapProgram $out/bin/wezterm-gui \
              --set WEZTERM_CONFIG_FILE $out/share/wezterm/wezterm.lua
          '';
        };

        smart-splits-plugin = smart-splits-plugin; # Temporarily allow
      };

    devShells."${system}".default = pkgs.mkShell {
      buildInputs = deps;
      shellHook = ''
        echo "wezTerm Config Dev Mode Enabled"
      '';
    };
  };
}
