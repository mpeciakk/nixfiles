{pkgs, ...}: {
  networking.networkmanager = {
    wifi.backend = "iwd";
  };
  networking.modemmanager.enable = false;
  users.users.m.extraGroups = ["networkmanager"];

  networking.wg-quick.interfaces.wg0 = {
    address = ["10.99.0.3/32"];
    privateKeyFile = "/persist/etc/wireguard/wg0.key";
    autostart = false;
    mtu = 1380;
    postUp = [
      "${pkgs.systemd}/bin/resolvectl dns wg0 192.168.0.106"
      "${pkgs.systemd}/bin/resolvectl domain wg0 '~local.peciak.xyz'"
      "${pkgs.systemd}/bin/resolvectl default-route wg0 false"
    ];
    peers = [
      {
        publicKey = "UU0IJZvVAopjk6CQeY10LgE5nO4IRht/t3rwAS4r5zo=";
        endpoint = "vpn.peciak.xyz:51820";
        allowedIPs = ["10.99.0.0/24" "192.168.1.0/24" "192.168.0.106/32" "192.168.0.108/32"];
        persistentKeepalive = 25;
      }
    ];
  };

  persist.directories."/etc/NetworkManager/system-connections" = "0700";
}
