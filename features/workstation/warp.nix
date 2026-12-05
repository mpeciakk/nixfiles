{pkgs, ...}: {
  services.cloudflare-warp = {
    enable = true;
    openFirewall = false;
  };
  persist.directories."/var/lib/cloudflare-warp" = "0700";
  # dhcpcd's resolv.conf hook runs `resolvconf -d` (RevertLink) on a link without DHCP DNS, wiping warp-split-dns
  networking.dhcpcd.denyInterfaces = ["CloudflareWARP"];

  services.resolved = {
    enable = true;
    # LLMNR responder and queries on every network; nothing here resolves single-label names through it
    settings.Resolve.LLMNR = false;
    # mDNS resolves and announces on every link, but nixos-fw drops incoming 5353, so it hears no one
    settings.Resolve.MulticastDNS = false;
    # no public fallback: if the DHCP/NM hook fails, DNS breaks visibly instead of bypassing AdGuard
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
