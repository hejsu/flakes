{ mkShell
, nil
, nixpkgs-fmt
, ...
}:

mkShell {
  packages = [
    nil
    nixpkgs-fmt
  ];
}
