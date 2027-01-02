{
  config,
  pkgs,
  ...
}: {
  powerManagement.cpuFreqGovernor = null;

  powerManagement.powerDownCommands = ''
    echo "s2idle-log before sleep: $(cat /sys/class/power_supply/macsmc-battery/capacity)% $(cat /sys/class/power_supply/macsmc-battery/energy_now)uWh"
  '';
  powerManagement.resumeCommands = ''
    echo "s2idle-log after wake-up: $(cat /sys/class/power_supply/macsmc-battery/capacity)% $(cat /sys/class/power_supply/macsmc-battery/energy_now)uWh"
  '';

  home.systemd.services.swayidle = {
    description = "Power off the panel after idle";
    after = ["graphical-session.target"];
    partOf = ["graphical-session.target"];
    wantedBy = ["graphical-session.target"];
    serviceConfig.ExecStart = let
      niri = "${config.programs.niri.package}/bin/niri";
    in "${pkgs.swayidle}/bin/swayidle -w timeout 360 '${niri} msg action power-off-monitors' resume '${niri} msg action power-on-monitors'";
  };

  services.upower.criticalPowerAction = "PowerOff";
}
