{
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    inputs.hjem.nixosModules.default
    (lib.mkAliasOptionModule ["home"] ["hjem" "users" "m"])
  ];

  systemd.services."hjem-activate@" = {
    path = [pkgs.jq];
    preStart = ''
      jq --raw-output0 '.files[].target' /var/lib/hjem/manifest-m.json |
        xargs -0 -I{} find {} -maxdepth 0 -xtype l -lname '/home/m/*' -print -delete || true
    '';
  };

  users.mutableUsers = false;

  users.users = {
    root.hashedPassword = "!";

    m = {
      isNormalUser = true;
      uid = 1000;
      extraGroups = ["wheel" "kvm" "dialout" "lp" "audio"];
      shell = pkgs.nushell;
      hashedPasswordFile = "/persist/secrets/m.passwd";
    };
  };

  environment.shells = [pkgs.nushell];
}
