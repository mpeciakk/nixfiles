{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    inputs.aurora.inputs.apple-silicon.nixosModules.default
    inputs.aurora.nixosModules.default
    inputs.aurora.nixosModules.installed
  ];

  nixpkgs.overlays = [
    inputs.aurora.inputs.apple-silicon.overlays.default
    inputs.aurora.overlays.default
  ];

  aurora.desktop = "minimal";
  aurora.kbdLight.enable = false;

  boot.loader.systemd-boot.configurationLimit = lib.mkForce 3;
  boot.loader.systemd-boot.editor = false;

  boot.kernelParams = [
    "sysctl.vm.mem_profiling=never"
    "kfence.deferrable=1"
  ];

  powerManagement.cpuFreqGovernor = null;

  powerManagement.powerDownCommands = ''
    echo "s2idle-log przed snem: $(cat /sys/class/power_supply/macsmc-battery/capacity)% $(cat /sys/class/power_supply/macsmc-battery/energy_now)uWh"
  '';
  powerManagement.resumeCommands = ''
    echo "s2idle-log po wybudzeniu: $(cat /sys/class/power_supply/macsmc-battery/capacity)% $(cat /sys/class/power_supply/macsmc-battery/energy_now)uWh"
  '';

  boot.bcache.enable = false;

  networking.networkmanager = {
    enable = true;
    wifi.backend = "iwd";
    dns = "systemd-resolved";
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

  hardware.bluetooth.enable = true;

  hardware.sensor.iio.enable = false;

  hjem.users.m.systemd.services.swayidle = {
    description = "Power off the panel after idle";
    after = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    wantedBy = ["graphical-session.target"];
    serviceConfig.ExecStart = let
      niri = "${config.programs.niri.package}/bin/niri";
    in "${pkgs.swayidle}/bin/swayidle -w timeout 360 '${niri} msg action power-off-monitors' resume '${niri} msg action power-on-monitors'";
  };

  services.upower.enable = true;
  services.upower.criticalPowerAction = "PowerOff";

  persist.directories = {
    "/etc/NetworkManager/system-connections" = "0700";
    "/var/lib/iwd" = "0700";
    "/var/lib/bluetooth" = "0700";
    "/var/lib/NetworkManager" = "0755";
    "/var/lib/systemd/backlight" = "0755";
  };
}
