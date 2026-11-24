let require_remote_clean ~control_path host =
  let cmd = "cat \"$HOME/" ^ Impure.rel_state ^ "\" 2>/dev/null || true" in
  let args = [
    "ssh"; "-n"; "-A";
    "-o"; "ControlMaster=auto";
    "-o"; "ControlPersist=10m";
    "-S"; control_path;
    host; cmd;
  ] in
  match String.trim (Sh.read ~stderr:`Null args) with
  | "" -> ()
  | s when (Impure.state_of_string ~source:(host ^ ":" ^ Impure.rel_state) s).active ->
      Env.fail "impure mode is active on %s; unswap there first" host
  | _ -> ()

let deploy_host ~control_path ~env host =
  Printf.printf "==> Deploying to %s...\n%!" host;
  require_remote_clean ~control_path host;
  Sh.run ~env [
    "nh"; "os"; "switch"; "-H"; host;
    "--elevation-strategy"; "empty-password";
    "--build-host"; host; "--target-host"; host;
  ]

let deploy_env ~opts =
  let root = Filename.dirname (Filename.dirname (Unix.realpath Sys.executable_name)) in
  let shim = Filename.concat root "libexec/sk" in
  if Sys.file_exists (Filename.concat shim "ssh") then
    let path = match Env.var "PATH" with Some p -> shim ^ ":" ^ p | None -> shim ^ ":/usr/bin:/bin" in
    ["NH_SSHOPTS", opts; "PATH", path]
  else
    ["NH_SSHOPTS", opts]

let deploy hosts =
  (* Use a dedicated agent-forwarding ControlMaster for deploy so nh and nix
     reuse one socket across build, diff, validation and pam_rssh activation.
     nh prepends `-A -o ControlPath=.../ssh-agent-%n` before NH_SSHOPTS; OpenSSH
     lets `-S` override `-o ControlPath=` (last `-S` wins, first `-o` wins), so
     placing user NH_SSHOPTS between `-S` and `-o ForwardAgent=yes` preserves
     user overrides for both forms. *)
  let sockets = Filename.concat Env.home ".ssh/sockets" in
  Sh.run ["mkdir"; "-p"; "-m"; "700"; sockets];
  let control_path = sockets ^ "/deploy-%r@%k:%p" in
  let opts =
    match Env.var "NH_SSHOPTS" with
    | Some user -> Printf.sprintf "-S %s %s -o ForwardAgent=yes" control_path user
    | None -> Printf.sprintf "-S %s -o ForwardAgent=yes" control_path
  in
  List.iter (deploy_host ~control_path ~env:(deploy_env ~opts)) hosts
