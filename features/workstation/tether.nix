{
  config,
  inputs,
  ...
}: {
  imports = [inputs.tether.nixosModules.default];

  programs.tether = {
    enable = true;
    bluetooth.enable = true;
  };

  systemd.packages = [config.programs.tether.package];
  systemd.user.services.tetherd.wantedBy = ["graphical-session.target"];
}
