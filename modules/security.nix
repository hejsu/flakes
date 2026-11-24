{ ... }:
{
  security.pam = {
    # NixOS uses root-managed /etc/ssh/authorized_keys.d/$ruser and
    # preserves SSH_AUTH_SOCK for sudo. Password authentication remains a fallback.
    rssh.enable = true;
    services.sudo.rssh = true;
  };

  # `nh os switch --target-host` runs 3 separate `ssh -T ... sudo` steps (switch,
  # profile set, boot). Without a TTY, sudo's default `timestamp_type=tty` falls
  # back to `ppid` and misses on every SSH exec, re-prompting pam_rssh 3 times.
  security.sudo.extraConfig = ''
    Defaults timestamp_type=global, timestamp_timeout=2
  '';
}
