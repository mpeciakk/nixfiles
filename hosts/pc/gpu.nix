{config, ...}: {
  services.xserver.videoDrivers = ["nvidia"];
  hardware.nvidia = {
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    nvidiaSettings = false;
  };
  services.lact = {
    enable = true;
    settings = {
      version = 7;
      daemon = {
        log_level = "info";
        admin_group = "wheel";
        disable_clocks_cleanup = false;
      };
      apply_settings_timer = 5;
      gpus."10DE:1F02-1458:3FDA-0000:01:00.0" = {
        fan_control_enabled = false;
        min_core_clock = 300;
        max_core_clock = 1600;
        gpu_clock_offsets."0" = 175;
      };
    };
  };
  services.acpid.enable = false;
  environment.sessionVariables = {
    __GL_SHADER_DISK_CACHE_SIZE = "12000000000";
  };
  boot.extraModprobeConfig = ''
    options nvidia NVreg_InitializeSystemMemoryAllocations=0
  '';
}
