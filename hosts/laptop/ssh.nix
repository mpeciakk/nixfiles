{
  aurora.openssh.startAtBoot = true;
  networking.firewall.extraCommands = ''
    iptables -A nixos-fw -i wlan0 -s 192.168.1.0/24 -p tcp --dport 22 -j nixos-fw-accept
  '';
}
