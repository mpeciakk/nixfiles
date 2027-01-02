{
  pkgs,
  dotfiles,
  ...
}: {
  hjem.users.m = {
    files = dotfiles.bin ["ernest-sesje"];

    systemd.services.ernest-sesje = {
      description = "Stan sesji Claude Code dla Ernesta";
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
