{pkgs, ...}: {
  services.cloudflare-warp = {
    enable = true;
    openFirewall = false;
  };
  systemd.services.cloudflare-warp.serviceConfig.LogLevelMax = "notice";
  persist.directories."/var/lib/cloudflare-warp" = "0700";
  networking.dhcpcd.denyInterfaces = ["CloudflareWARP"];

  services.resolved = {
    enable = true;
    settings.Resolve.LLMNR = false;
    settings.Resolve.MulticastDNS = false;
    settings.Resolve.FallbackDNS = [];
  };

  systemd.services.warp-split-dns = {
    description = "Split DNS: local.animativ.dev przez tunel WARP do 10.200.200.153";
    bindsTo = ["sys-subsystem-net-devices-CloudflareWARP.device"];
    after = ["sys-subsystem-net-devices-CloudflareWARP.device" "systemd-resolved.service"];
    wantedBy = ["sys-subsystem-net-devices-CloudflareWARP.device"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = [
        "${pkgs.systemd}/bin/resolvectl dns CloudflareWARP 10.200.200.153"
        "${pkgs.systemd}/bin/resolvectl domain CloudflareWARP ~local.animativ.dev"
        "${pkgs.systemd}/bin/resolvectl default-route CloudflareWARP false"
      ];
    };
  };
}
