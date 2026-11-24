# profiles/networks/pek.nix --- Beijing / Mainland China network environment
{ ... }: {
  time.timeZone = "Asia/Shanghai";

  location = {
    latitude = 39.9042;
    longitude = 116.4074;
  };

  # Domestic NTP sources
  networking.timeServers = [
    "ntp.aliyun.com"
    "ntp.tencent.com"
  ];

  # Domestic nixpkgs cache mirror (shared caches live in modules/preset.nix).
  nix.settings.substituters = [
    "https://avoidtuna.mirrors.cernet.edu.cn/nix-channels/store"
  ];
}
