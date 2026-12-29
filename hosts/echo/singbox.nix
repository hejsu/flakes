{ ... }: {
  modules.services.sing-box.subscription.enable = true;

  services.sing-box.settings = {
    inbounds = [
      {
        type = "socks";
        tag = "egress-socks";
        listen = "127.0.0.1";
        listen_port = 1080;
        users = [
          { username = "egress-1"; password = ""; }
          { username = "egress-2"; password = ""; }
        ];
      }
    ];

    route.rules = [
      # Bypass Tailscale's underlay before the subscription's sniff/proxy rules.
      {
        inbound = [ "tun-in" ];
        process_name = [ "tailscaled" ".tailscaled-wrapped" ];
        action = "bypass";
      }
      # Bind local routing identities to subscription-provided outbounds.
      {
        inbound = [ "egress-socks" ];
        auth_user = [ "egress-1" ];
        action = "route";
        outbound = "Hong Kong | 07";
      }
      {
        inbound = [ "egress-socks" ];
        auth_user = [ "egress-2" ];
        action = "route";
        outbound = "Hong Kong | 08";
      }
    ];
  };

  networking.firewall = {
    trustedInterfaces = [ "tun0" ];
    interfaces.tailscale0.allowedTCPPorts = [ 9091 ];
  };
}
