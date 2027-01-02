{
  inputs,
  pkgs,
  ...
}: {
  hjem.users.m.packages = [
    (inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      flags = [
        "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,VaapiOnNvidiaGPUs,VaapiIgnoreDriverChecks"
        "--enable-gpu-rasterization"
        "--enable-zero-copy"
        "--ignore-gpu-blocklist"
      ];
    })
    pkgs.pwvucontrol
    pkgs.obsidian
    pkgs.spotify
  ];
}
