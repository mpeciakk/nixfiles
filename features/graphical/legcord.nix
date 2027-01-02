{
  lib,
  pkgs,
  ...
}: {
  home.packages = [
    (pkgs.legcord.overrideAttrs (old: {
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
        gappsWrapperArgs+=(--prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [pkgs.pipewire pkgs.libpulseaudio pkgs.stdenv.cc.cc.lib]})
      '';
    }))
  ];
}
