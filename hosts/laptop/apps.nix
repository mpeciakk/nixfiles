{
  inputs,
  pkgs,
  ...
}: {
  home.packages = [
    (inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      flags = ["--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL,VaapiIgnoreDriverChecks"];
    })
    pkgs.brightnessctl
    pkgs.rustdesk-flutter
  ];
}
