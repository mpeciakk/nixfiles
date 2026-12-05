{config, ...}: {
  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "26.11";

  nix = {
    channel.enable = false;
    daemonCPUSchedPolicy = "idle";

    settings = {
      experimental-features = ["nix-command" "flakes"];
      use-xdg-base-directories = true;
      auto-optimise-store = true;
      warn-dirty = false;
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  programs.nh = {
    enable = true;
    flake = "/home/m/projects/nixfiles";
  };
  environment.sessionVariables.NH_FLAKE = config.programs.nh.flake;

  systemd.services.nix-daemon.serviceConfig.CPUWeight = "idle";
}
