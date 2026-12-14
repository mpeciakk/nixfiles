{
  lib,
  pkgs,
  dotfiles,
  ...
}: let
  stateDir = "/home/m/.local/share/herdr-state";
  sessionDir = "/home/m/.config/herdr";

  herdr = lib.hiPrio (pkgs.writeShellScriptBin "herdr" ''
    if [ $# -eq 0 ]; then herdr-sync takeover; fi
    exec ${pkgs.herdr}/bin/herdr "$@"
  '');

  syncService = verb: {
    description = "herdr-sync ${verb}";
    path = [pkgs.bash pkgs.herdr pkgs.libnotify];
    startLimitIntervalSec = 0;
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "%h/.local/bin/herdr-sync ${verb}";
    };
  };
in {
  systemd.services.herdr-presleep = {
    description = "herdr-sync presleep";
    wantedBy = ["sleep.target"];
    before = ["sleep.target"];
    path = [pkgs.bash pkgs.herdr pkgs.jq pkgs.mutagen];
    environment.MUTAGEN_DATA_DIRECTORY = "/home/m/.local/share/mutagen";
    serviceConfig = {
      Type = "oneshot";
      User = "m";
      ExecStart = "/home/m/.local/bin/herdr-sync presleep";
      TimeoutStartSec = 40;
    };
  };

  systemd.user.tmpfiles.users.m.rules = ["d ${stateDir} 0700 - - -"];

  hjem.users.m = {
    packages = [herdr];
    files = dotfiles.bin ["herdr-sync"];

    systemd.services = {
      herdr-export = syncService "export";
      herdr-guard = syncService "guard";
    };

    systemd.paths = {
      herdr-export = {
        wantedBy = ["default.target"];
        pathConfig.PathChanged = ["${sessionDir}/session.json" "${sessionDir}/session-history.json"];
      };
      herdr-guard = {
        wantedBy = ["default.target"];
        pathConfig.PathChanged = "${stateDir}/takeover";
      };
    };
  };
}
