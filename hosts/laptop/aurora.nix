{inputs, ...}: {
  imports = [
    inputs.aurora.inputs.apple-silicon.nixosModules.default
    inputs.aurora.nixosModules.default
    inputs.aurora.nixosModules.installed
  ];

  assertions = [
    {
      assertion = inputs.nixpkgs.lastModified >= inputs.aurora.inputs.nixpkgs.lastModified;
      message = "nixpkgs is older than Aurora's nixpkgs, so niri may fail to load Aurora's Mesa; run nix flake update nixpkgs";
    }
  ];

  nixpkgs.overlays = [inputs.aurora.overlays.default];

  aurora.desktop = "minimal";
  aurora.kbdLight.enable = false;
  aurora.flatpak.enable = false;
  aurora.fexMesa.enable = false;

  hardware.sensor.iio.enable = false;
}
