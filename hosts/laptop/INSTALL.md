# Instalacja `laptop` obok Aurory

Aurora Installer zakłada zaszyfrowany dysk i swój mały system, a `install.sh` stawia na tym samym dysku nasz. Skrypt niczego nie kasuje ani nie formatuje. Aurora zostaje jako droga powrotna.

## Zanim zaczniesz

1. Na `pc` muszą być aktualne:
   - domknięcie systemu w `/mnt/backup/laptop-nix-cache`,
   - backup laptopa w `/mnt/backup/laptop-nixos-2027-01-01`, z plikami z `/home` zmienionymi od czasu jego zrobienia.
2. Nie uruchamiaj `nh os switch` na `laptop`, dopóki gałąź nie trafi do `main`, a mutagen nie przeniesie jej na laptop. Repo z backupu opisuje jeszcze system na Asahi.

## 1. macOS

Zaktualizuj macOS do 27.2 lub nowszego: System Settings → General → Software Update. Na starszym Aurora Installer odmówi, bo na tym modelu (J413) stawia Linuksa na firmwarze z 27.2. Aktualizacja podnosi firmware całego Maca, a obecnego Linuksa nikt na nim nie sprawdzał, dlatego backup musi być kompletny już przed nią.

Potem stary Linux: w Aurora Installerze otwórz menu Installation i wybierz **Erase Linux…**. To kasuje go bezpowrotnie, więc dopiero po kompletnym backupie. Jego miejsce wraca do macOS, a dwa systemy o tych samych etykietach zatrzymałyby skrypt.

Na końcu wybierz:

- system: **Aurora NixOS**, pulpit: **Minimal (shell)**;
- **Encrypt**: włączone. Bez szyfrowania skrypt odmówi i trzeba instalować od nowa;
- rozmiar: co najmniej 120 GB.

## 2. Pierwszy start Aurory

Kreator na konsoli pyta kolejno:

- `Linux username`: `m`;
- `Computer name`: dowolna;
- `Linux password`: **hasło konta `m` z obecnego systemu**. To samo hasło otwiera potem dysk, a nasz system loguje nim od razu do sesji i odblokowuje keyring.

Kreator pokaże raz klucz odzyskiwania dysku. Zapisz go poza laptopem.

Po zalogowaniu:

```sh
nmtui                          # Wi-Fi z tej samej sieci co pc
sudo systemctl start sshd
ip -4 addr                     # adres do następnego kroku
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

## 3. Instalacja z `pc`

```sh
hosts/laptop/install.sh <ip> /mnt/backup/laptop-nixos-2027-01-01 /mnt/backup/laptop-nix-cache
```

Przy pytaniu o klucz hosta porównaj odcisk z tym, który pokazało `ssh-keygen` na laptopie, i dopiero wtedy wpisz `yes`.

Skrypt wysyła ok. 41 GB (przy 9 MB/s ponad godzinę), pyta o hasło do `sudo` na Aurorze, pokazuje partycje i czeka na `tak`. Laptop podłącz do zasilania. Kończy słowem `GOTOWE`. Przerwany można uruchomić od nowa, dopóki nasz system ani razu nie wstał.

Potem na `laptop`: `sudo reboot`.

## 4. Pierwszy start naszego systemu

Sprawdź po kolei:

1. Hasło do dysku wpisuje się z wbudowanej klawiatury, a sesja otwiera się bez drugiego hasła. Jeśli pojawia się tuigreet, hasło dysku jest inne niż hasło konta; zmienia je `sudo cryptsetup luksChangeKey /dev/disk/by-label/nixos-luks`.
2. `systemctl --failed` nic nie pokazuje.
3. Działają Wi-Fi, dźwięk, podświetlenie, uśpienie i wybudzenie, monitor `DP-1`.
4. Jeśli obraz zaczyna się pod notchem: `aurora-control notch on`. Wybór zostaje na stałe.

Touch ID:

```sh
fprintd-enroll
sudo -k; sudo true             # pierwszy raz pyta jeszcze o hasło
sudo -k; sudo true             # teraz działa palec
```

Odciski dodawaj tylko w naszym systemie, nie w Aurorze. Jeśli dodawanie się nie udaje, `sudo aurora-xart reset-touchid` czyści stan czujnika. Sprawdź też okno z prośbą o hasło administratora i odblokowanie 1Password.

Na końcu `mutagen-sessions` zakłada synchronizację od nowa. Najpierw porównaj katalogi z `pc`, bo pierwsza synchronizacja przenosi różnice w obie strony.

Pierwszy `nh os switch` może zapisać nowy program rozruchowy Aurory na próbę. Przy następnym starcie wpisz hasło do dysku od razu, bo próba jest cofana, jeśli system nie wstanie w 12 minut.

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

Touch ID w Aurorze jest po instalacji wyłączony (`/etc/modprobe.d/sep-moved-to-nixfiles.conf`), żeby nie ruszyła ze starym stanem Secure Enclave.

## Gdy wszystko działa

Aurora zajmuje miejsce, a w jej `/home/m/aurora-install` leżą kopie backupu i domknięcia, razem z hashem hasła i kluczem WireGuarda. Zdecyduj wtedy, czy skasować jej subvolumy `root` i `home`. Po skasowaniu droga powrotna opisana wyżej znika.
