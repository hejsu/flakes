# Fleet-wide evaluation: every host toplevel and flake-defined image must evaluate.
{ lib, pkgs, flake }:

let
  discard = builtins.unsafeDiscardStringContext;
  flakePrefix = "${discard (toString flake)}/";

  customImages = c:
    lib.unique (lib.concatMap
      (d: lib.optionals (lib.hasPrefix flakePrefix d.file) (builtins.attrNames d.value))
      (c.options.image.modules.definitionsWithLocations or [ ]));

  evaluated = {
    nixos = lib.mapAttrs
      (_: c: {
        toplevel = discard c.config.system.build.toplevel.drvPath;
        images = lib.genAttrs (customImages c) (n: discard c.config.system.build.images.${n}.drvPath);
      })
      flake.nixosConfigurations;

    darwin = lib.mapAttrs
      (_: c: discard c.config.system.build.toplevel.drvPath)
      flake.darwinConfigurations;
  };
in
pkgs.writeText "checks-eval.json" (builtins.toJSON evaluated)
