# profiles/network/ts0 -- join this machine to a tailnet ("tailscale 0")
{ config, lib, ... }: {
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
    openFirewall = true;

    extraSetFlags = [
      "--accept-dns=true"
      "--accept-routes=true"
      "--operator=${config.user.name}"
    ];

    serve.enable = lib.mkDefault (
      config.services.tailscale.serve.services != { }
      || config.services.tailscale.serve.configFile != null
    );
  };

  # Upstream tailscale-serve only orders after tailscaled/tailscaled-set and can
  # race tailscaled startup with "unexpected state: NoState" during switches.
  systemd.services.tailscale-serve = lib.mkIf config.services.tailscale.serve.enable {
    after = [ "tailscale-online.target" ];
    wants = [ "tailscale-online.target" ];
  };
}
