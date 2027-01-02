{pkgs, ...}: {
  home = {
    files.".claude/skills/ernest" = {
      source = "/home/m/projects/ernest/skills/ernest";
      clobber = true;
    };

    systemd.services.ernest-sesje = {
      description = "Claude Code session status for Ernest";
      wantedBy = ["default.target"];
      path = [pkgs.bash pkgs.curl pkgs.jq "/etc/profiles/per-user/m"];
      serviceConfig = {
        ExecStart = "%h/projects/ernest/scripts/ernest-sesje";
        Restart = "on-failure";
        RestartPreventExitStatus = 78;
      };
    };
  };
}
