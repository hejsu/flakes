{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    hjem = {
      url = "github:feel-co/hjem";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix.url = "github:Mic92/sops-nix";
    llm-agents.url = "github:numtide/llm-agents.nix";

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, ... }:
    with import ./lib { inherit (nixpkgs) lib; };
    mkFlake inputs {
      systems = [ "aarch64-darwin" "x86_64-linux" ];
      hosts = mapHosts ./hosts;

      devShells.default = ./shell.nix;
      checks = mapModules ./tests import;

      modules = mapModules ./modules id;
      profiles = mapModules ./profiles id;
      packages = mapModules ./packages id;
      overlays = mapModules ./overlays import;
    };
}
