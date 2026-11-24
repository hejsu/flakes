{ mkShell
, callPackage
, nil
, nixpkgs-fmt
, ocamlPackages
, ...
}:

mkShell {
  inputsFrom = [ (callPackage ./packages/sk { }) ];
  packages = [
    nil
    nixpkgs-fmt
    ocamlPackages.ocaml-lsp
    ocamlPackages.ocamlformat
  ];
}
