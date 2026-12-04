# OpenChamber web UI for OpenCode on the LAN / Tailscale 4via6.
{ self, config, lib, pkgs, ... }: {
  networking.firewall.allowedTCPPorts = [ 6767 ];

  sops.secrets."openchamber-ui-password" = { };
  sops.templates."openchamber.env" = {
    owner = config.user.name;
    restartUnits = [ "openchamber.service" ];
    content = ''
      OPENCHAMBER_UI_PASSWORD="${config.sops.placeholder."openchamber-ui-password"}"
    '';
  };

  systemd.services.openchamber = {
    description = "OpenChamber web UI for OpenCode";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];

    environment = {
      SHELL = "${pkgs.bashInteractive}/bin/bash";

      OPENCHAMBER_RELAY_HOST = "off";
      OPENCHAMBER_HOST = "192.168.10.10";
      OPENCHAMBER_DATA_DIR = "${config.home.dataDir}/openchamber";
      OPENCHAMBER_LAN_URL = "http://syd.lan.aoran.eu.org:6767";
      OPENCHAMBER_TERMINAL_SHELL = "${pkgs.fish}/bin/fish";
    };

    # OpenChamber persists its own JWT secret in this directory, so sessions
    # survive restarts and global sign-out keeps working.
    preStart = ''
      install -d -m 0700 "${config.home.dataDir}/openchamber"
    '';

    serviceConfig = {
      User = config.user.name;
      WorkingDirectory = config.home.dir;

      EnvironmentFile = config.sops.templates."openchamber.env".path;

      ExecStart =
        "${pkgs.bashInteractive}/bin/bash -lc "
        + lib.escapeShellArg (
          "exec ${lib.getExe self.inputs.llm-agents.packages.openchamber}"
          + " --foreground --port 6767"
        );

      # Retry if the LAN address has not arrived via DHCP at boot.
      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStopSec = 30;
    };
  };
}
