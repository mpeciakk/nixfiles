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
      message = "nixpkgs jest starsze niż nixpkgs Aurory, więc niri może nie wczytać jej Mesy; uruchom nix flake update nixpkgs";
    }
  ];

  nixpkgs.overlays = [
    inputs.aurora.inputs.apple-silicon.overlays.default
    inputs.aurora.overlays.default
    (_: prev: {
      aurora-apfs-engine = assert lib.assertMsg (prev.aurora-apfs-engine.version == "0.1.0-ceffd9e0f3ac")
      "Aurora zmieniła wersję APFS na ${prev.aurora-apfs-engine.version}; sprawdź, czy przypięta w hosts/laptop/hardware.nix jest jeszcze potrzebna";
        prev.aurora-apfs-engine.override rec {
          pin = {
            version = "0.1.0";
            commit = "65e54ae3b0cdb7dc875172030b01d1988e84a5e5";
          };
          src = prev.fetchurl {
            url = "https://codeload.github.com/aurora-silicon/apfs/tar.gz/${pin.commit}";
            hash = "sha256-xiDVUF0wnrkUk9uOwSVP6mQL/V8k5jryg1poVhjQGyo=";
          };
        };
    })
  ];

  aurora.desktop = "minimal";
  aurora.kbdLight.enable = false;

  boot.loader.systemd-boot.configurationLimit = lib.mkForce 2;
  boot.loader.systemd-boot.editor = false;

  boot.kernelParams = [
    "sysctl.vm.mem_profiling=never"
    "kfence.deferrable=1"
  ];

  boot.kernelPackages = lib.mkForce (pkgs.linux-asahi.override {
    _kernelPatches = [
      {
        name = "g14-27.2-gpu-memory-floor";
        patch = pkgs.fetchpatch {
          url = "https://github.com/aurora-silicon/linux/commit/d25bc299a2764df3cfa06681d2822bdbe88d2248.patch";
          includes = ["drivers/gpu/drm/asahi/g14_v27_2.rs"];
          hash = "sha256-xvCn44hSM/atbIfev4KkqEwFMfVOo+bU5pJEVtCx/jE=";
        };
      }
    ];
  });

  system.activationScripts.firmware-fallback.text = ''
    mkdir -p /lib
    ln -sfn /run/current-system/firmware /lib/firmware
  '';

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

  persist.directories."/etc/NetworkManager/system-connections" = "0700";
}
