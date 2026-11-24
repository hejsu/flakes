# sk

OCaml dotfiles helper (plain `Unix` + `cmdliner` + `yojson`), installed into `PATH` via `modules/home.nix` alongside `programs.nh` (reading `NH_FLAKE`, `SK_HOSTS`, `SK_INPUTS`, with optional `SK_HOST` override).

```sh
nix run path:.#sk -- help  # standalone from the dotfiles root
```

Development with `direnv`:

```sh
cd packages/sk
direnv allow
dune build
dune runtest
dune exec sk -- help
```
