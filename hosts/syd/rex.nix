# Rex server via upstream NixOS module, running under the primary user.
{ self, config, lib, ... }: {
  imports = [ self.modules.rex.default ];

  services.rex = {
    enable = true;
    user = config.user.name;
    group = config.user.group;
    socketMode = "0600";
  };

  environment.variables.REX_SERVER = config.services.rex.socketPath;

  systemd.services.rex = {
    restartIfChanged = false;
    serviceConfig.UMask = lib.mkForce "0022";
  };
}
