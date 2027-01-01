{pkgs, ...}: {
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "fprintd.service" &&
          action.lookup("verb") == "stop" &&
          subject.user == "m") {
        return polkit.Result.YES;
      }
    });
  '';

  environment.systemPackages = [pkgs.aurora-touchid-rearm];
}
