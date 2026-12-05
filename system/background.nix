{
  systemd.slices.background.sliceConfig = {
    CPUWeight = "idle";
  };

  systemd.services = {
    nix-gc.serviceConfig = {
      Slice = "background.slice";
      CPUSchedulingPolicy = "idle";
    };
    "btrfs-scrub@".serviceConfig.Slice = "background.slice";
  };
}
