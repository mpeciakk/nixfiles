{
  inputs,
  pkgs,
  ...
}: {
  hjem.users.m.packages = [
    (inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      flags = ["--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,VaapiIgnoreDriverChecks"];
    })
    pkgs.brightnessctl
    pkgs.obsidian
    pkgs.rustdesk-flutter
  ];
}
