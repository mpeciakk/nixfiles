{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  nixpkgs.overlays = [inputs.nix-cachyos-kernel.overlays.pinned];
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto;
  services.scx-loader = {
    enable = true;
    config = {
      default_sched = "scx_lavd";
      default_mode = "Auto";
      scheds.scx_lavd.auto_mode = ["--performance"];
    };
  };
  nix.settings = {
    extra-substituters = ["https://cache.lantian.pub/lantian"];
    extra-trusted-public-keys = ["lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="];
  };

  boot.initrd.availableKernelModules = ["nvme" "xhci_pci" "ahci" "usbhid" "sd_mod"];
  boot.kernelModules = {
    "kvm-intel" = true;
    atkbd = lib.mkForce false;
  };
  boot.kernelParams = ["systemd.machine_id=firmware" "sysctl.vm.mem_profiling=never"];
  boot.loader.efi.canTouchEfiVariables = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;
  services.pipewire.extraConfig.pipewire."92-min-quantum"."context.properties"."default.clock.min-quantum" = 1024;

  fileSystems = {
    "/boot" = {
      device = "/dev/disk/by-label/BOOT";
      fsType = "vfat";
      options = ["fmask=0077" "dmask=0077"];
    };
    "/mnt/backup" = {
      device = "/dev/disk/by-label/backup";
      fsType = "btrfs";
      options = ["nofail" "x-systemd.automount" "noatime" "compress=zstd:3"];
    };
  };
  services.btrfs.autoScrub.fileSystems = ["/mnt/backup"];
  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="block", KERNEL=="sd[a-z]", ENV{ID_MODEL}=="TOSHIBA_HDWD110", RUN+="${pkgs.hdparm}/bin/hdparm -S 120 /dev/%k"
  '';

  services.xserver.videoDrivers = ["nvidia"];
  hardware.graphics.enable32Bit = true;
  hardware.nvidia = {
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    nvidiaSettings = false;
  };
  services.lact = {
    enable = true;
    settings = {
      version = 7;
      daemon = {
        log_level = "info";
        admin_group = "wheel";
        disable_clocks_cleanup = false;
      };
      apply_settings_timer = 5;
      gpus."10DE:1F02-1458:3FDA-0000:01:00.0" = {
        fan_control_enabled = false;
        min_core_clock = 300;
        max_core_clock = 1600;
        gpu_clock_offsets."0" = 175;
      };
    };
  };
  services.acpid.enable = false;
  services.usbmuxd.enable = true;
  environment.sessionVariables = {
    __GL_SHADER_DISK_CACHE_SIZE = "12000000000";
  };
  boot.extraModprobeConfig = ''
    options nvidia NVreg_InitializeSystemMemoryAllocations=0
    options hid_apple fnmode=2
  '';
  boot.blacklistedKernelModules = [
    "ucsi_ccg"
    "gigabyte_wmi"
    "snd_sof_pci_intel_cnl"
    "snd_soc_avs"
    "mei_hdcp"
    "mei_pxp"
    "i2c_nvidia_gpu"
    "apple_mfi_fastcharge"
    "parport_pc"
    "iwlwifi"
    "cfg80211"
  ];

  networking.dhcpcd.wait = "background";

  hardware.bluetooth.enable = true;

  persist.directories = {
    "/var/lib/dhcpcd" = "0755";
    "/var/lib/bluetooth" = "0700";
    "/var/lib/lockdown" = "2775";
  };

  networking.dhcpcd.denyInterfaces = ["veth*" "docker*" "br-*"];
}
