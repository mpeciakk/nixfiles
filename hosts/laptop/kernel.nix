{lib, ...}: {
  boot.loader.systemd-boot.configurationLimit = lib.mkForce 2;
  boot.loader.systemd-boot.editor = false;

  boot.bcache.enable = false;
}
