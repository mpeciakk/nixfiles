{inputs, ...}: {
  imports = [inputs.tether.nixosModules.default];

  programs.tether = {
    enable = true;
    bluetooth.enable = true;
  };
}
