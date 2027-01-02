{
  pkgs,
  dotfiles,
  ...
}: {
  hjem.users.m = {
    files = dotfiles.bin ["ernest-sesje"];

    systemd.services.ernest-sesje = {
      description = "Claude Code session status for Ernest";
      wantedBy = ["default.target"];
      restartTriggers = [../../bin/ernest-sesje];
      path = [pkgs.bash pkgs.curl pkgs.jq "/etc/profiles/per-user/m"];
      serviceConfig = {
        ExecStart = "%h/.local/bin/ernest-sesje";
        Restart = "on-failure";
        RestartPreventExitStatus = 78;
      };
    };
  };
}
