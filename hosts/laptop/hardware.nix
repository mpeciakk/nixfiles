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

  assertions = [
    {
      assertion = inputs.nixpkgs.lastModified >= inputs.aurora.inputs.nixpkgs.lastModified;
      message = "nixpkgs is older than Aurora's nixpkgs, so niri may fail to load Aurora's Mesa; run nix flake update nixpkgs";
    }
  ];

  nixpkgs.overlays = [
    inputs.aurora.overlays.default
  ];

  aurora.desktop = "minimal";
  aurora.kbdLight.enable = false;
  aurora.flatpak.enable = false;
  aurora.fexMesa.enable = false;

  boot.loader.systemd-boot.configurationLimit = lib.mkForce 2;
  boot.loader.systemd-boot.editor = false;

  system.activationScripts.firmware-fallback.text = ''
    mkdir -p /lib
    ln -sfn /run/current-system/firmware /lib/firmware
  '';

  powerManagement.cpuFreqGovernor = null;

  powerManagement.powerDownCommands = ''
    echo "s2idle-log before sleep: $(cat /sys/class/power_supply/macsmc-battery/capacity)% $(cat /sys/class/power_supply/macsmc-battery/energy_now)uWh"
  '';
  powerManagement.resumeCommands = ''
    echo "s2idle-log after wake-up: $(cat /sys/class/power_supply/macsmc-battery/capacity)% $(cat /sys/class/power_supply/macsmc-battery/energy_now)uWh"
  '';

  boot.bcache.enable = false;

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

  hardware.sensor.iio.enable = false;

  home.systemd.services.swayidle = {
    description = "Power off the panel after idle";
    after = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    wantedBy = ["graphical-session.target"];
    serviceConfig.ExecStart = let
      niri = "${config.programs.niri.package}/bin/niri";
    in "${pkgs.swayidle}/bin/swayidle -w timeout 360 '${niri} msg action power-off-monitors' resume '${niri} msg action power-on-monitors'";
  };

  services.upower.criticalPowerAction = "PowerOff";

  persist.directories."/etc/NetworkManager/system-connections" = "0700";
}
