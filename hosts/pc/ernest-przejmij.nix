{
  pkgs,
  dotfiles,
  ...
}: {
  hjem.users.m = {
    files = dotfiles.bin ["ernest-przejmij"];

    systemd.services.ernest-przejmij = {
      description = "Sesje Claude Code przeniesione z laptopa";
      wantedBy = ["default.target"];
      path = [pkgs.bash];
      startLimitIntervalSec = 0;
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "%h/.local/bin/ernest-przejmij";
        KillMode = "process";
      };
    };

    systemd.paths.ernest-przejmij = {
      wantedBy = ["default.target"];
      pathConfig.PathExistsGlob = "%h/.claude/projects/.przeniesione/*.json";
    };
  };
}
