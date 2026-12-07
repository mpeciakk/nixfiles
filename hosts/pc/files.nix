{dotfiles, ...}: {
  hjem.users.m.xdg.config.files.wireplumber.source = dotfiles.source "config/wireplumber";
  hjem.users.m.xdg.config.files."dotfiles/wallpaper-dark.png".source = ./wallpaper-dark.png;
  hjem.users.m.xdg.config.files."dotfiles/wallpaper-light.png".source = ./wallpaper-light.png;

  hjem.users.m.xdg.config.files."niri/output.kdl".text = ''
    output "GIGA-BYTE TECHNOLOGY CO., LTD. M27UP 0x01010101" {
        mode "3840x2160@143.851"
        scale 1.5
        position x=0 y=0
        variable-refresh-rate on-demand=true
        focus-at-startup
    }

    output "HDMI-A-1" {
        mode "1920x1080@144"
        scale 1.0
        position x=2560 y=0
    }
  '';
}
