{
  config,
  lib,
  ...
}: {
  options.persist.directories = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = {};
  };

  config = {
    persist.directories."/var/log/journal" = "0755";

    fileSystems = let
      btrfs = subvol: {
        device = "/dev/disk/by-label/nixos";
        fsType = "btrfs";
        options = ["subvol=${subvol}" "compress=zstd:3" "noatime"];
      };
    in
      {
        "/" = btrfs "@root";
        "/nix" = btrfs "@nix";
        "/persist" = btrfs "@persist" // {neededForBoot = true;};
        "/var/lib" = {
          device = "/persist/var/lib";
          fsType = "none";
          options = ["bind"];
          neededForBoot = true;
        };
        "/var/lib/nixos" = btrfs "@nixos-state" // {neededForBoot = true;};
        "/home" = btrfs "@home" // {neededForBoot = true;};
      }
      // lib.mapAttrs (dir: _: {
        device = "/persist${dir}";
        fsType = "none";
        options = ["bind"];
      })
      config.persist.directories;

    services.btrfs.autoScrub = {
      enable = true;
      fileSystems = ["/nix"];
    };

    system.activationScripts.persist-dirs.text = lib.concatStrings (lib.mapAttrsToList (dir: mode: ''
        mkdir -p -m ${mode} /persist${dir}
      '')
      config.persist.directories);

    services.journald.settings.Journal = {
      Storage = "persistent";
      SystemMaxUse = "1G";
    };

    services.logrotate.enable = false;

    boot.initrd.systemd.services.rollback-root = {
      description = "Roll back btrfs @root to @root-blank";
      wantedBy = ["initrd.target"];
      requires = ["dev-disk-by\\x2dlabel-nixos.device"];
      after = ["dev-disk-by\\x2dlabel-nixos.device"];
      before = ["sysroot.mount"];
      unitConfig.DefaultDependencies = "no";
      serviceConfig.Type = "oneshot";
      script = ''
        mkdir -p /btrfs
        mount -t btrfs -o subvol=/ /dev/disk/by-label/nixos /btrfs

        if [ -e /btrfs/@root-new ]; then
          btrfs subvolume delete --recursive /btrfs/@root-new
        fi
        btrfs subvolume snapshot /btrfs/@root-blank /btrfs/@root-new
        if [ -e /btrfs/@persist/etc/machine-id ]; then
          install -D -m 0444 /btrfs/@persist/etc/machine-id /btrfs/@root-new/etc/machine-id
        fi

        if [ -e /btrfs/@root ]; then
          mkdir -p /btrfs/@root-old
          id=$(btrfs inspect-internal rootid /btrfs/@root)
          stamp=$(date -u --date="@$(stat -c %Y /btrfs/@root)" +%Y-%m-%d_%H%M%SZ)-$id
          mv -T /btrfs/@root "/btrfs/@root-old/$stamp"
        fi
        mv /btrfs/@root-new /btrfs/@root

        for d in /btrfs/@root-old/*; do
          [ "$(stat -c %i "$d")" = 256 ] || continue
          id=$(btrfs inspect-internal rootid "$d") || continue
          [ -n "$id" ] || continue
          printf '%s %s\n' "$id" "$d"
        done | sort -n | head -n -10 | cut -d' ' -f2- |
          while IFS= read -r d; do
            btrfs subvolume delete --recursive "$d" || true
          done
        umount /btrfs
      '';
    };
  };
}
