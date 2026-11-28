{
  # no IOWeight: neither "none" (pc) nor mq-deadline (laptop) implements io.weight (it needs BFQ or iocost)
  systemd.slices.background.sliceConfig = {
    CPUWeight = "idle";
  };

  systemd.services = {
    nix-gc.serviceConfig = {
      Slice = "background.slice";
      # sched_ext (lavd on pc) ignores the slice's cpu.weight but honours SCHED_IDLE; btrfs-scrub has it upstream
      CPUSchedulingPolicy = "idle";
    };
    "btrfs-scrub@".serviceConfig.Slice = "background.slice";
  };
}
