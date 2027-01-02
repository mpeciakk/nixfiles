{
  virtualisation.docker.enable = true;
  virtualisation.docker.enableOnBoot = false;
  virtualisation.docker.daemon.settings = {
    ip = "127.0.0.1";
    default-network-opts.bridge."com.docker.network.bridge.host_binding_ipv4" = "127.0.0.1";
  };
  users.users.m.extraGroups = ["docker"];
  persist.directories."/var/lib/docker" = "0710";
}
