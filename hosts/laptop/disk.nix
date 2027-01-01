{
  boot.initrd.luks.devices.nixos = {
    device = "/dev/disk/by-label/nixos-luks";
    allowDiscards = true;
  };

  boot.initrd.systemd.services.aurora-vendor-firmware = {
    unitConfig.DefaultDependencies = false;
    wants = ["cryptsetup-pre.target"];
  };

  boot.initrd.systemd.units."dev-disk-by\\x2dlabel-nixos.device" = {
    overrideStrategy = "asDropin";
    text = ''
      [Unit]
      JobRunningTimeoutSec=infinity
    '';
  };

  fileSystems = {
    "/boot" = {
      device = "LABEL=EFI - AUROR";
      fsType = "vfat";
      options = ["fmask=0077" "dmask=0077"];
    };
    "/var/lib" = {
      device = "/persist/var/lib";
      fsType = "none";
      options = ["bind"];
      neededForBoot = true;
    };
  };
}
