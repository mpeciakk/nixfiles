{
  lib,
  pkgs,
  ...
}: {
  boot.kernelPackages = lib.mkForce (pkgs.linux-asahi.override {
    _kernelPatches = [
      {
        name = "g14-27.2-gpu-memory-floor";
        patch = pkgs.fetchpatch {
          url = "https://github.com/aurora-silicon/linux/commit/d25bc299a2764df3cfa06681d2822bdbe88d2248.patch";
          includes = ["drivers/gpu/drm/asahi/g14_v27_2.rs"];
          hash = "sha256-xvCn44hSM/atbIfev4KkqEwFMfVOo+bU5pJEVtCx/jE=";
        };
      }
    ];
  });

  nixpkgs.overlays = lib.mkAfter [
    (_: prev: {
      aurora-apfs-engine = assert lib.assertMsg (prev.aurora-apfs-engine.version == "0.1.0-ceffd9e0f3ac")
      "Aurora moved APFS to ${prev.aurora-apfs-engine.version}; check whether the version pinned in hosts/laptop/gpu-memory-floor.nix is still needed";
        prev.aurora-apfs-engine.override rec {
          pin = {
            version = "0.1.0";
            commit = "65e54ae3b0cdb7dc875172030b01d1988e84a5e5";
          };
          src = prev.fetchurl {
            url = "https://codeload.github.com/aurora-silicon/apfs/tar.gz/${pin.commit}";
            hash = "sha256-xiDVUF0wnrkUk9uOwSVP6mQL/V8k5jryg1poVhjQGyo=";
          };
        };
    })
  ];
}
