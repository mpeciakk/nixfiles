#!/usr/bin/env bash
set -euo pipefail

staging=aurora-install
esp_label="EFI - AUROR"

die() {
  echo "STOP: $*" >&2
  exit 1
}

cache_files() {
  echo nix-cache-info
  nix path-info -r --json --json-format 1 --store "file://$1" "$2" |
    jq -r 'to_entries[] | (.key | ltrimstr("/nix/store/") | split("-")[0] + ".narinfo"), .value.url'
}

send_from_pc() {
  local backup=$2 cache=$3 repo toplevel files
  target=m@$1
  repo=$(cd "$(dirname "$0")/../.." && pwd)
  toplevel=${TOPLEVEL:-$(nix eval --raw "$repo#nixosConfigurations.laptop.config.system.build.toplevel")}
  [ -e "$backup/root/DONE" ] || die "backup w $backup jest niepełny"

  control=$(mktemp -d)
  trap 'ssh -o ControlPath="$control/%C" -O exit "$target" 2>/dev/null || true; rm -rf "$control"' EXIT
  files=$control/files
  cache_files "$cache" "$toplevel" >"$files" || die "w $cache nie ma całego domknięcia $toplevel"

  local options=(-o ControlMaster=auto -o ControlPersist=yes -o "ControlPath=$control/%C"
    -o "UserKnownHostsFile=$control/known_hosts" -o StrictHostKeyChecking=ask)
  local push=(rsync -aH --info=progress2 -e "ssh ${options[*]}" "--rsync-path=nix shell nixpkgs#rsync -c rsync")
  # shellcheck disable=SC2029
  ssh "${options[@]}" "$target" "mkdir -p $staging/home $staging/nix-cache"

  echo "[1/3] domknięcie systemu"
  "${push[@]}" --files-from="$files" "$cache/" "$target:$staging/nix-cache/"
  echo "[2/3] stan systemu"
  "${push[@]}" "$backup/root/"{persist,nixos-state,docker-volumes}.tar.zst "$backup/root/SHA256SUMS" "$0" "$target:$staging/"
  echo "[3/3] katalog domowy bez .cache i stanu mutagena"
  "${push[@]}" --delete --exclude=/.cache --exclude=/.local/share/mutagen "$backup/home/m/" "$target:$staging/home/"

  ssh -t "${options[@]}" "$target" "sudo bash $staging/$(basename "$0") --on-laptop $toplevel"
}

nixos_install_keeping_stage2() {
  AURORA_DEVICE_TREE_ESP=/nonexistent AURORA_STAGE2_HELPER=true nixos-install "$@"
}

install_on_laptop() {
  local toplevel=$1 src root_dev luks esp top subvol label other answer
  src=$(cd "$(dirname "$0")" && pwd)
  [ "$(id -u)" = 0 ] || die "ta część wymaga roota"

  root_dev=$(findmnt -nvo SOURCE /)
  [ "$(findmnt -no FSTYPE /)" = btrfs ] || die "root nie jest na btrfs, to nie jest świeża Aurora"
  luks=$(cryptsetup status "$root_dev" 2>/dev/null | awk '$1 == "device:" {print $2}')
  cryptsetup isLuks --type luks2 "${luks:-/dev/null}" || die "dysk nie jest zaszyfrowany: w Aurora Installerze zabrakło szyfrowania"
  [[ $(cryptsetup luksDump "$luks") != *aurora-sep* ]] ||
    die "Aurora zapieczętowała dysk w Secure Enclave, a nasz system otwiera go zwykłym hasłem"
  esp=$(findmnt -nvo SOURCE /boot/efi) || die "brak /boot/efi"
  [ "$(blkid -s LABEL -o value "$esp")" = "$esp_label" ] || die "partycja EFI $esp ma inną etykietę niż $esp_label"
  [ -s /boot/efi/m1n1/boot.bin ] || die "$esp nie ma m1n1/boot.bin"
  for label in nixos nixos-luks "$esp_label"; do
    for other in $(blkid -t "LABEL=$label" -o device); do
      [[ " $(realpath "$root_dev" "$luks" "$esp" | xargs) " == *" $(realpath "$other") "* ]] ||
        die "$other to druga partycja o etykiecie $label (stary system?)"
    done
  done
  (cd "$src" && sha256sum --check --ignore-missing --quiet SHA256SUMS) || die "backup nie zgadza się z sumami"

  lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS
  echo
  echo "Obok Aurory na $luks powstanie $toplevel. Nic nie jest kasowane ani formatowane."
  read -rp "Wpisz tak, żeby zacząć: " answer
  [ "$answer" = tak ] || die "przerwane"

  top=$(mktemp -d)
  mount -o subvolid=5 "$root_dev" "$top"
  [ ! -e "$top/@root-old" ] || die "ten system już raz wstał, ponowna instalacja nadpisałaby jego dane"
  for subvol in @root @nix @persist @nixos-state @home; do
    [ -e "$top/$subvol" ] || btrfs subvolume create "$top/$subvol"
  done
  [ -e "$top/@root-blank" ] || btrfs subvolume snapshot -r "$top/@root" "$top/@root-blank"
  umount "$top"
  trap 'umount -R /mnt 2>/dev/null || true' EXIT

  cryptsetup config "$luks" --label nixos-luks
  btrfs filesystem label / nixos

  local btrfs_options=compress=zstd:3,noatime
  mkdir -p /mnt
  mount -o "subvol=@root,$btrfs_options" "$root_dev" /mnt
  mkdir -p /mnt/{nix,persist,home,boot,var/lib}
  mount -o "subvol=@nix,$btrfs_options" "$root_dev" /mnt/nix
  mount -o "subvol=@persist,$btrfs_options" "$root_dev" /mnt/persist
  mount -o "subvol=@home,$btrfs_options" "$root_dev" /mnt/home
  mount --bind /boot/efi /mnt/boot

  echo "[1/5] /persist"
  local untar=(tar --acls --xattrs "--xattrs-include=*" --numeric-owner -I zstd -xpf)
  "${untar[@]}" "$src/persist.tar.zst" -C /mnt/persist
  "${untar[@]}" "$src/docker-volumes.tar.zst" -C /mnt/persist
  mkdir -p /mnt/persist/var/lib/nixos
  mount --bind /mnt/persist/var/lib /mnt/var/lib
  mount -o "subvol=@nixos-state,$btrfs_options" "$root_dev" /mnt/var/lib/nixos
  "${untar[@]}" "$src/nixos-state.tar.zst" -C /mnt/var/lib/nixos

  echo "[2/5] /home/m"
  mkdir -p /mnt/home/m
  cp -a --reflink=always "$src/home/." /mnt/home/m/
  chown -R 1000:100 /mnt/home/m
  chmod 700 /mnt/home/m

  echo "[3/5] system"
  nix --extra-experimental-features nix-command copy --no-check-sigs --from "file://$src/nix-cache" --to /mnt "$toplevel"

  echo "[4/5] bootloader"
  cmp /run/current-system/aurora-dtb-abi "/mnt$toplevel/aurora-dtb-abi" ||
    die "Aurora z instalatora i ten config mają inne DT ABI, więc powrót do Aurory by nie zadziałał"
  if [ ! -e /mnt/boot/EFI/aurora-grub/grub.efi ]; then
    mkdir -p /mnt/boot/EFI/aurora-grub
    cp /mnt/boot/EFI/BOOT/BOOT*.EFI /mnt/boot/EFI/aurora-grub/grub.efi.new
    sync -f /mnt/boot
    mv /mnt/boot/EFI/aurora-grub/grub.efi.new /mnt/boot/EFI/aurora-grub/grub.efi
  fi
  nixos_install_keeping_stage2 --root /mnt --system "$toplevel" --no-root-passwd --no-channel-copy
  printf 'title Aurora\nefi /EFI/aurora-grub/grub.efi\n' >/mnt/boot/loader/entries/aurora.conf

  echo "[5/5] stan Touch ID"
  find /var/lib -mindepth 1 -maxdepth 1 \( -name 'aurora-sep*' -o -name 'apple-sep*' -o -name fprint \) \
    -exec cp -a -t /mnt/persist/var/lib/ {} +
  echo "install apple_sep /run/current-system/sw/bin/false" >/etc/modprobe.d/sep-moved-to-nixfiles.conf
  umount -R /mnt
  sync
  df -h /boot/efi
  echo "GOTOWE. Następny krok: sudo reboot"
}

case "${1:-}" in
  --on-laptop) install_on_laptop "$2" ;;
  "" | -*) die "użycie: $0 <ip laptopa> <katalog backupu> <katalog cache'a Nix>" ;;
  *) send_from_pc "$1" "$2" "$3" ;;
esac
