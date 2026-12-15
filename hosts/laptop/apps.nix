{
  inputs,
  lib,
  pkgs,
  ...
}: {
  hjem.users.m.packages = [
    ((inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
        flags = ["--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,VaapiIgnoreDriverChecks"];
      })
      .overrideAttrs (old: {
        src = lib.throwIf (old.version != "0.22.5.1") "hosts/laptop/apps.nix: nowy hash arm64 helium dla ${old.version} albo usuń override, jeśli PR #7 jest w upstreamie" (pkgs.fetchurl {
          inherit (old.src) url;
          hash = "sha256-SLSCDvhNa3vhOCjVoBg+GiHV1pqhvsZBDQWm0g3/qQI=";
        });
        preFixup = let
          ozoneArg = "--add-flags \"\\\${NIXOS_OZONE_WL:+\\\${WAYLAND_DISPLAY:+--ozone-platform-hint=auto}}\"";
        in
          lib.throwIfNot (lib.hasInfix ozoneArg old.preFixup) "hosts/laptop/apps.nix: linia ozone w helium.nix się zmieniła — sprawdź upstream i usuń override"
          (lib.replaceStrings [ozoneArg] [""] old.preFixup);
      }))
    pkgs.brightnessctl
    pkgs.obsidian
    pkgs.rustdesk-flutter
  ];
}
