# OpenCode server (6767) and OpenChamber web UI (6768) on LAN / Tailscale 4via6.
{ self, config, lib, pkgs, ... }: {
  networking.firewall.allowedTCPPorts = [ 6767 6768 ];

  sops.secrets."opencode-password" = { };
  sops.secrets."openchamber-ui-password" = { };

  # `serve --service` reads credentials from this file and advertises itself in
  # ~/.local/state/opencode/service.json, which local TUI clients discover and
  # reuse instead of starting a second background server.
  sops.templates."opencode-service" = {
    path = "${config.home.configDir}/opencode/service.json";
    owner = config.user.name;
    mode = "0600";
    restartUnits = [ "opencode.service" ];
    content = ''
      {
        "hostname": "0.0.0.0",
        "port": 6767,
        "password": "${config.sops.placeholder."opencode-password"}"
      }
    '';
  };

  # OpenChamber reuses the opencode.service backend on :6767 rather than spawning
  # its own; OPENCODE_PASSWORD authenticates against that backend.
  sops.templates."openchamber.env" = {
    owner = config.user.name;
    restartUnits = [ "openchamber.service" ];
    content = ''
      OPENCHAMBER_UI_PASSWORD="${config.sops.placeholder."openchamber-ui-password"}"
      OPENCODE_PASSWORD="${config.sops.placeholder."opencode-password"}"
    '';
  };

  systemd.services.opencode = {
    description = "OpenCode server";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];

    environment = {
      SHELL = "${pkgs.bashInteractive}/bin/bash";
    };

    serviceConfig = {
      User = config.user.name;
      WorkingDirectory = config.home.dir;

      ExecStart =
        "${pkgs.bashInteractive}/bin/bash -lc "
        + lib.escapeShellArg (
          "exec ${lib.getExe self.inputs.llm-agents.packages.opencode2}"
          + " serve --service"
        );

      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStopSec = 30;
    };
  };

  systemd.services.openchamber = {
    description = "OpenChamber web UI for OpenCode";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" "opencode.service" ];
    wants = [ "opencode.service" ];

    environment = {
      SHELL = "${pkgs.bashInteractive}/bin/bash";

      OPENCHAMBER_RELAY_HOST = "off";
      OPENCHAMBER_HOST = "192.168.10.10";
      OPENCHAMBER_DATA_DIR = "${config.home.dataDir}/openchamber";
      OPENCHAMBER_LAN_URL = "http://syd.lan.aoran.eu.org:6768";
      OPENCHAMBER_TERMINAL_SHELL = "${pkgs.fish}/bin/fish";

      OPENCODE_SKIP_START = "true";
      OPENCODE_HOST = "http://127.0.0.1:6767";
    };

    # Reuse the existing data directory (and its JWT secret) so sessions,
    # settings, and paired devices survive.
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
          + " --foreground --port 6768"
        );

      # Retry if the LAN address has not arrived via DHCP at boot.
      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStopSec = 30;
    };
  };
}
