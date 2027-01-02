{
  systemd.slices.background.sliceConfig = {
    CPUWeight = "idle";
  };

  systemd.services = {
    nix-daemon.serviceConfig = {
      Slice = "background.slice";
      OOMScoreAdjust = 1000;
    };
    nix-gc.serviceConfig = {
      Slice = "background.slice";
      CPUSchedulingPolicy = "idle";
    };
    "btrfs-scrub@".serviceConfig.Slice = "background.slice";
  };
}
