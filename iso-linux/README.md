# ISO Linux : UNIX V6 et V7 sous SIMH

Deux ISO CD (release `iso-linux-0.1`) : noyau Linux de Debian 13, BusyBox, GRUB (BIOS et UEFI), SIMH 3.9-0.

## Utiliser
Au prompt `#` : `pdp11 v6.ini` puis `rkunix`, `root` ; ou `pdp11 v7.ini` puis `boot`, `hp(0,0)nunix`, Ctrl-D, `root`/`root`.
Sortie : `sync`, Ctrl-E, `exit`.

## Captures (QEMU, sans retouche)

V6, UEFI : `ls /bin` puis `ls / | wc`
![V6 UEFI](captures/v6-uefi.png)

V7, UEFI : `boot`, `login: root`, `ls`
![V7 UEFI](captures/v7-uefi.png)

V6, BIOS
![V6 BIOS](captures/v6-bios.png)

V7, BIOS
![V7 BIOS](captures/v7-bios.png)

## Teste / non teste
QEMU, UEFI et BIOS, 1 Go, 1 CPU. Parallels : ISO V6, demarrage et saisie au clavier au prompt.
Non teste : V7 sous Parallels, materiel reel, cle USB, Secure Boot.

## Licences
UNIX V6/V7 : licence SCO, usage non commercial (LICENCE-UNIX.txt, jointe a la release). Linux, BusyBox, GRUB : GPL. SIMH : MIT.
