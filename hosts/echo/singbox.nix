{ config, lib, pkgs, ... }: {
  modules.services.sing-box.subscription.enable = true;

  sops.secrets = {
    "singbox-ss-server-key".restartUnits = [ "sing-box.service" ];
    "singbox-ss-user0-key".restartUnits = [ "sing-box.service" ];
  };

  services.sing-box.settings = {
    inbounds = [
      {
        type = "shadowsocks";
        tag = "gw-ss";
        listen = "::";
        listen_port = 38443;
        network = "tcp";
        method = "2022-blake3-aes-128-gcm";
        password._secret = config.sops.secrets."singbox-ss-server-key".path;
        users = [
          {
            name = "user0";
            password._secret = config.sops.secrets."singbox-ss-user0-key".path;
          }
        ];
      }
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

    outbounds = [
      { type = "direct"; tag = "gw-direct"; }
    ];

    route.rules = [
      # Bypass Tailscale's underlay before the subscription's sniff/proxy rules.
      {
        inbound = [ "tun-in" ];
        process_name = [ "tailscaled" ".tailscaled-wrapped" ];
        action = "bypass";
      }
      {
        inbound = [ "gw-ss" ];
        auth_user = [ "user0" ];
        domain = [ "cpa.blenny-ayu.ts.net" ];
        network = "tcp";
        port = [ 80 ];
        action = "route";
        outbound = "gw-direct";
        # Publish the existing CPA and Keeper entry through a fixed local backend.
        override_address = "127.0.0.1";
        override_port = 8315;
      }
      {
        inbound = [ "gw-ss" ];
        action = "reject";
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
    allowedTCPPorts = [ 38443 ];
    interfaces.tailscale0.allowedTCPPorts = [ 9091 ];
  };
}
