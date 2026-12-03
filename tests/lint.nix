# Static Nix lint: fail on unused bindings and module arguments.
{ pkgs, flake }:

pkgs.runCommand "checks-lint" {
  src = flake;
  nativeBuildInputs = [ pkgs.deadnix ];
} ''
  deadnix --fail --no-lambda-arg "$src"
  touch "$out"
''
