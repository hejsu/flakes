# profiles/networks/tyo.nix --- Tokyo / Overseas high-speed network environment
{ ... }: {
  time.timeZone = "Asia/Tokyo";

  location = {
    latitude = 35.6762;
    longitude = 139.6503;
  };

  # Japan local NTP sources
  networking.timeServers = [
    "ntp.nict.jp"
    "time.cloudflare.com"
  ];
}
