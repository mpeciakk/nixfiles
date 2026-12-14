{
  inputs,
  lib,
  pkgs,
  ...
}: {
  hjem.users.m.packages = [
    ((inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
        flags = [
          "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,VaapiOnNvidiaGPUs,VaapiIgnoreDriverChecks,HeuristicMemorySaver:threshold_percent/95/threshold_mb/1000000/minimum_time_in_background/15m"
          "--enable-gpu-rasterization"
          "--enable-zero-copy"
          "--ignore-gpu-blocklist"
        ];
      })
      .overrideAttrs (old: {
        preFixup = let
          ozoneArg = "--add-flags \"\\\${NIXOS_OZONE_WL:+\\\${WAYLAND_DISPLAY:+--ozone-platform-hint=auto}}\"";
        in
          lib.throwIfNot (lib.hasInfix ozoneArg old.preFixup) "hosts/pc/apps.nix: linia ozone w helium.nix się zmieniła — sprawdź upstream i usuń override"
          (lib.replaceStrings [ozoneArg] [""] old.preFixup);
      }))
    pkgs.pwvucontrol
    pkgs.obsidian
    pkgs.spotify
  ];
}
