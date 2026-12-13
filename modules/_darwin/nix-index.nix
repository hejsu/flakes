# Darwin parity for NixOS's programs.nix-index Fish command-not-found hook.
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.nix-index;
  wrapper = pkgs.writeScript "command-not-found" ''
    #!${pkgs.bash}/bin/bash
    source ${cfg.package}/etc/profile.d/command-not-found.sh
    command_not_found_handle "$@"
  '';
in
{
  config = lib.mkIf cfg.enable {
    programs.fish.interactiveShellInit = ''
      function __fish_command_not_found_handler --on-event fish_command_not_found
        ${wrapper} $argv
      end
    '';
  };
}
