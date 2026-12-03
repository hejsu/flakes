let gc ~user ~keep ~keep_since ~prune_direnv ~dry ~ask =
  let scope = if user then "user" else "all" in
  let flags =
    ["--optimise"; "--keep"; string_of_int keep]
    @ (if prune_direnv then [] else ["--no-direnv"])
    @ (match keep_since with Some d -> ["--keep-since"; d] | None -> [])
    @ (if dry then ["--dry"] else [])
    @ (if ask then ["--ask"] else [])
  in
  Sh.run (["nh"; "clean"; scope] @ flags)
