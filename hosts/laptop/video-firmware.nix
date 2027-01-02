{
  system.activationScripts.firmware-fallback.text = ''
    mkdir -p /lib
    ln -sfn /run/current-system/firmware /lib/firmware
  '';
}
