{
  services.openssh = {
    enable = true;
    openFirewall = false;
    hostKeys = [
      {
        path = "/persist/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
    ];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = ["m"];
    };
  };
  networking.firewall.interfaces.enp4s0.allowedTCPPorts = [22];
  users.users.m.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFuAnxb9ukfxvQFf4JDL1e1XNzlKG9XWFbJXq0wVhOpr id_ed25519"
  ];
}
