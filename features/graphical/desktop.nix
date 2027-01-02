{
  inputs,
  pkgs,
  dotfiles,
  ...
}: {
  xdg.mime.defaultApplications =
    {
      "inode/directory" = "yazi.desktop";
      "application/zip" = "yazi.desktop";
      "application/json" = "dev.zed.Zed.desktop";
      "text/markdown" = "dev.zed.Zed.desktop";
    }
    // pkgs.lib.genAttrs (map (t: "image/${t}") ["png" "jpeg" "gif" "webp" "bmp" "avif" "tiff"]) (_: "imv.desktop");

  home = {
    packages = with pkgs; [
      kitty
      quickshell
      glib
      xwayland-satellite
      cliphist
      wl-clipboard
      zed-editor
      obsidian
      (legcord.overrideAttrs (old: {
        postPatch =
          (old.postPatch or "")
          + ''
            test -f src/main.ts
            autoPatchelf() { :; }
            cat >> src/main.ts <<'EOF'

            app.on("web-contents-created", (_event, contents) => {
                contents.setWebRTCIPHandlingPolicy("default_public_and_private_interfaces");
            });
            EOF
          '';
        preInstall = ''
          gappsWrapperArgs+=(--prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [pipewire libpulseaudio stdenv.cc.cc.lib]})
        '';
      }))
      mpv
      ffmpeg
      playerctl
      imv
      catppuccin-cursors.mochaDark
      inputs.jfsh.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    xdg.config.files =
      dotfiles.link "niri" ["config.kdl" "input.kdl" "layout.kdl" "workspace.kdl" "window_rules.kdl" "bindings.kdl" "animations.kdl"]
      // dotfiles.link "kitty" ["kitty.conf" "theme.conf"]
      // dotfiles.link "uwsm" ["env"]
      // dotfiles.link "mpv" ["mpv.conf"]
      // {
        "quickshell".source = "/home/m/projects/quickshell-dynamic-island";
        "xdg-terminals.list".source = dotfiles.source "config/xdg-terminals.list";
      };

    xdg.data.files =
      builtins.listToAttrs (map (n: {
        name = "applications/${n}.desktop";
        value.text = ''
          [Desktop Entry]
          Type=Application
          Name=${n}
          Hidden=true
        '';
      }) ["nvim" "uuctl"])
      // {
        "applications/yazi.desktop".text = ''
          [Desktop Entry]
          Type=Application
          Name=Yazi
          Icon=yazi
          Exec=kitty yazi %f
          Terminal=false
          MimeType=inode/directory;
        '';
      };
  };
}
