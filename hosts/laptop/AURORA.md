# Aurora obok `laptop`

Na tej samej zaszyfrowanej partycji stoi mały system Aurory, zostawiony jako droga powrotna. Skrypt i instrukcja przenosin z 1 stycznia 2027 są w historii: `git show 59432e5:hosts/laptop/install.sh` i `git show 59432e5:hosts/laptop/INSTALL.md`.

## Powrót do Aurory

- Z menu: przy starcie przytrzymaj spację i wybierz `Aurora`.
- Z macOS, gdy menu nie działa: zamontuj partycję `EFI - AUROR` i skopiuj `EFI/aurora-grub/grub.efi` na `EFI/BOOT/BOOTAA64.EFI`.

  ```sh
  diskutil list                                  # znajdź EFI - AUROR
  sudo diskutil mount /dev/diskXsY
  cd "/Volumes/EFI - AUROR" && cp EFI/aurora-grub/grub.efi EFI/BOOT/BOOTAA64.EFI
  ```

  Nasz system wraca po skopiowaniu `EFI/systemd/systemd-bootaa64.efi` na `EFI/BOOT/BOOTAA64.EFI`.

Powrót jest pewny do pierwszej aktualizacji wejścia `aurora` w `flake.lock`: nowszy program rozruchowy może nie pasować do starego kernela w Aurorze.

## Program rozruchowy

`nh os switch` może zapisać nowy program rozruchowy Aurory na próbę. Przy następnym starcie wpisz hasło do dysku od razu, bo próba jest cofana, jeśli system nie wstanie w 12 minut.

## Touch ID

Odciski dodawaj (`fprintd-enroll`) tylko w naszym systemie, nie w Aurorze. Jeśli dodawanie się nie udaje, `sudo aurora-xart reset-touchid` czyści stan czujnika. W Aurorze Touch ID jest wyłączony (`/etc/modprobe.d/sep-moved-to-nixfiles.conf`), żeby nie ruszyła ze starym stanem Secure Enclave.

## Usunięcie Aurory

W jej `/home/m/aurora-install` leżą kopie backupu i domknięcia, razem z hashem hasła i kluczem WireGuarda. Gdy droga powrotna nie jest już potrzebna, skasuj jej subvolumy `root` i `home`.
