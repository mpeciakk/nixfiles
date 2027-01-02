{pkgs, ...}: {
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
}
