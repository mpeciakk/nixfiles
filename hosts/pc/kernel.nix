{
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

  boot.kernelModules = {
    "kvm-intel" = true;
    atkbd = lib.mkForce false;
  };
  boot.kernelParams = ["systemd.machine_id=firmware" "sysctl.vm.mem_profiling=never"];
  boot.loader.efi.canTouchEfiVariables = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;

  boot.extraModprobeConfig = ''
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
}
