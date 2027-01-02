# Aurora next to `laptop`

The encrypted partition also holds a small Aurora system, kept as a way back. The script and instructions of the move from 1 January 2027 are in the history: `git show 59432e5:hosts/laptop/install.sh` and `git show 59432e5:hosts/laptop/INSTALL.md` (in Polish).

## Going back to Aurora

- From the menu: hold the space bar at boot and pick `Aurora`.
- From macOS, when the menu does not work: mount the `EFI - AUROR` partition and copy `EFI/aurora-grub/grub.efi` over `EFI/BOOT/BOOTAA64.EFI`.

  ```sh
  diskutil list                                  # find EFI - AUROR
  sudo diskutil mount /dev/diskXsY
  cd "/Volumes/EFI - AUROR" && cp EFI/aurora-grub/grub.efi EFI/BOOT/BOOTAA64.EFI
  ```

  To return to NixOS, copy `EFI/systemd/systemd-bootaa64.efi` over `EFI/BOOT/BOOTAA64.EFI`.

The way back is certain only until the first update of the `aurora` input in `flake.lock`: a newer bootloader may not match Aurora's old kernel.

## Bootloader

`nh os switch` may install a new Aurora bootloader on trial. At the next boot, type the disk password right away: the trial is reverted if the system is not up within 12 minutes.

## Touch ID

Enroll fingerprints (`fprintd-enroll`) only in NixOS, not in Aurora. If enrolling fails, `sudo aurora-xart reset-touchid` clears the sensor state. Touch ID is disabled in Aurora (`/etc/modprobe.d/sep-moved-to-nixfiles.conf`) so that it does not start with an old Secure Enclave state.
