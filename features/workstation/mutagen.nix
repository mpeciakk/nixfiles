{
  pkgs,
  dotfiles,
  ...
}: {
  environment.sessionVariables.MUTAGEN_DATA_DIRECTORY = "$HOME/.local/share/mutagen";
  users.users.m.linger = true;

  hjem.users.m = {
    packages = [pkgs.mutagen];

    files = dotfiles.bin ["mutagen-check" "mutagen-sessions"];

    systemd.services.mutagen = {
      description = "Mutagen daemon";
      wantedBy = ["default.target"];
      restartTriggers = [pkgs.mutagen];
      path = [pkgs.openssh];
      serviceConfig = {
        ExecStart = "${pkgs.mutagen}/bin/mutagen daemon run";
        Restart = "on-failure";
      };
    };
  };
}
