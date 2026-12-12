{pkgs, ...}: {
  environment.etc."cups/client.conf".text = ''
    ServerName 192.168.1.109
  '';
  environment.systemPackages = [pkgs.cups];
}
