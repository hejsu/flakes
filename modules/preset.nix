# NixOS system defaults. Darwin excludes this module in its adaptation layer.
# Role-specific maintenance and security stay in profiles.
{ config, pkgs, ... }:

{
  # Required on remote targets for `nh os switch --target-host` package diffs.
  environment.systemPackages = [ pkgs.dix ];

  nix.optimise.automatic = true;
  nix.settings = {
    warn-dirty = false;
    use-xdg-base-directories = true;
    trusted-users = [ config.user.name "root" ];
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [
      "https://suspen.cachix.org?priority=20"
      "https://cache.numtide.com"
    ];
    trusted-public-keys = [
      "suspen.cachix.org-1:RU+fX6MttiKajapdYBEOEbq/nuQGl5Qb8BTPTkLs4TU="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  networking = {
    nftables.enable = true;
    useDHCP = false;
    useNetworkd = true;
  };

  systemd.network = {
    # networkd uses the first matching file. Host-specific rules such as
    # 10-eth0 take precedence over this wired DHCP fallback.
    networks."99-wired" = {
      matchConfig.Name = "eth* en*";
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = true;
      };
      linkConfig.RequiredForOnline = false;
    };

    wait-online.enable = false;
  };

  services.resolved.settings.Resolve.LLMNR = "no";

  services.journald.settings.Journal.SystemMaxUse = "200M";
}
