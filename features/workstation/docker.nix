{
  virtualisation.docker.enable = true;
  virtualisation.docker.enableOnBoot = false;
  users.users.m.extraGroups = ["docker"];
  persist.directories."/var/lib/docker" = "0710";
}
