# Static image isolation and dependency checks, not build/boot acceptance tests.
{ lib, pkgs, flake }:

let
  daily = flake.nixosConfigurations.syd.config;
  cfg = daily.system.build.images.vhdx.passthru.config;
  init = cfg.systemd.services.register-nix-paths;

  failures = lib.runTests {
    testNoRuntimeInitializer = {
      expr = daily.systemd.services ? register-nix-paths;
      expected = false;
    };
    testHostMountsPreserved = {
      expr = cfg.fileSystems;
      expected = daily.fileSystems;
    };
    testNoRuntimeRepartitioning = {
      expr = cfg.systemd.repart.enable || cfg.boot.initrd.systemd.repart.enable;
      expected = false;
    };
    testGcGuard = {
      expr = builtins.elem "register-nix-paths.service" cfg.systemd.services.nix-gc.requires
        && builtins.elem "nix-gc.service" init.before;
      expected = true;
    };
    testDaemonGuard = {
      expr = builtins.elem "register-nix-paths.service" cfg.systemd.sockets.nix-daemon.requires
        && builtins.elem "register-nix-paths.service" cfg.systemd.services.nix-daemon.requires;
      expected = true;
    };
  };
in
lib.throwIf (failures != [ ]) "syd-image checks failed:\n${builtins.toJSON failures}"
  (pkgs.writeText "checks-syd-image" "ok\n")
