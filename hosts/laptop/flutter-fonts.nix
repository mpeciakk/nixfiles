{pkgs, ...}: {
  systemd.tmpfiles.rules = ["L+ /usr/share/fonts - - - - ${pkgs.dejavu_fonts}/share/fonts/truetype"];
}
