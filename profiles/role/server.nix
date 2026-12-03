# profiles/role/server.nix
#
# Unattended maintenance and security policy for NixOS servers.
{ lib, ... }: {
  home.impure.enable = false;

  # Clean unattended machines, retaining two weeks and at least three generations.
  programs.nh.clean = {
    enable = true;
    dates = "weekly";
    extraArgs = "--keep 3 --keep-since 14d --no-direnv";
  };

  security.protectKernelImage = true;

  virtualisation.oci-containers.backend = "podman";

  # Power
  powerManagement.cpuFreqGovernor = lib.mkDefault "ondemand";

  services.journald.settings.Journal.MaxRetentionSec = "21d";

  systemd.oomd.enableSystemSlice = true;
}
