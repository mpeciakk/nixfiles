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

  security.pam.services.polkit-1.rules.auth.fprintd.settings.timeout = 300;

  environment.systemPackages = [pkgs.aurora-touchid-rearm];
}
