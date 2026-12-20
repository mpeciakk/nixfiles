{
  inputs,
  pkgs,
  ...
}: let
  entry = id: name: exec: {
    name = "applications/${id}.desktop";
    value.text = ''
      [Desktop Entry]
      Type=Application
      Name=${name}
      Exec=${exec}
      Icon=rusty-teams
      StartupWMClass=${id}
      Terminal=false
      Categories=Network;InstantMessaging;Chat;
    '';
  };
in {
  hjem.users.m = {
    packages = [inputs.rusty-teams.packages.${pkgs.stdenv.hostPlatform.system}.default];

    xdg.data.files = builtins.listToAttrs [
      (entry "rusty-teams" "Teams (Animativ)" "teams")
      (entry "rusty-teams-wat" "Teams (WAT)" "teams --account wat")
      (entry "rusty-teams-szkola" "Teams (Szkoła)" "teams --account szkola")
    ];
  };
}
