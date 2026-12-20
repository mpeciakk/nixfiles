{pkgs, ...}: {
  programs.gamemode.enable = true;
  programs.steam = {
    enable = true;
    protontricks.enable = true;
  };
  boot.kernelModules = ["ntsync"];
  users.users.m.extraGroups = ["gamemode"];

  hjem.users.m.packages = with pkgs; [
    lutris
    mangohud
    prismlauncher
  ];

  hjem.users.m.xdg.data.files = {
    "jdks/17".source = pkgs.jdk17;
    "jdks/21".source = pkgs.jdk21;
    "jdks/25".source = pkgs.jdk25;
  };
}
