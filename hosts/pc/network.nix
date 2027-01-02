{
  networking.dhcpcd = {
    wait = "background";
    denyInterfaces = ["veth*" "docker*" "br-*"];
  };
  networking.firewall.interfaces.enp4s0.allowedTCPPorts = [22];
  services.usbmuxd.enable = true;
}
