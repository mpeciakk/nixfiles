{
  config,
  lib,
  pkgs,
  ...
}: let
  session = "uwsm start niri-session";
  tuigreet = ["${pkgs.tuigreet}/bin/tuigreet" "--cmd" session];

  diskPasswordGreeter = pkgs.writers.writePython3 "disk-password-greeter" {flakeIgnore = ["E501"];} ''
    import json
    import os
    import socket
    import struct

    TUIGREET = json.loads("""${builtins.toJSON tuigreet}""")

    greetd = socket.socket(socket.AF_UNIX)
    greetd.connect(os.environ["GREETD_SOCK"])
    replies = greetd.makefile("rb")


    def ask(**request):
        body = json.dumps(request).encode()
        greetd.sendall(struct.pack("=I", len(body)) + body)
        size, = struct.unpack("=I", replies.read(4))
        return json.loads(replies.read(size))["type"]


    if ask(type="create_session", username="m") == "success":
        ask(type="start_session", cmd=["${session}"], env=[])
    else:
        ask(type="cancel_session")
        os.execv(TUIGREET[0], TUIGREET)
  '';
in {
  services.greetd.settings.default_session.command = lib.mkForce "${diskPasswordGreeter}";

  security.pam.services.greetd.rules.auth = {
    first-login-since-boot = {
      order = 10000;
      control = "[success=ignore ignore=ignore default=1]";
      modulePath = "${config.security.pam.package}/lib/security/pam_exec.so";
      args = ["quiet" "${pkgs.coreutils}/bin/mkdir" "/run/disk-password-login"];
    };
    disk-password = {
      order = 10050;
      control = "optional";
      modulePath = "${config.systemd.package}/lib/security/pam_systemd_loadkey.so";
    };
  };
}
