# ISO Linux : UNIX V6 et V7 sous SIMH

Recette des deux ISO CD de la release `iso-linux-0.1` : noyau Linux de Debian 13, BusyBox, GRUB (BIOS et UEFI), SIMH 3.9-0.

## Reconstruire
Preparer un dossier `linux/` avec `construire.sh`, un sous-dossier `sortie/` vide et un sous-dossier `in/` contenant :
`pdp11.linux-x86_64` (SIMH 3.9-0 lie statiquement), `v6.dsk` (V6 amelioree), `v7-rp06-0.disk`, `v6.ini`, `v7.ini`, `LICENCE-UNIX.txt`.
Les binaires et les disques ne sont pas dans git.

    docker run --rm --platform linux/amd64 -v "$PWD":/w debian:trixie sh /w/construire.sh

Le conteneur prend les paquets Debian du jour : les versions et les sommes peuvent differer de `PAQUETS.txt` et `SHA256SUMS`.

## Utiliser
Au prompt `#` : `pdp11 v6.ini` puis `rkunix`, `root` ; ou `pdp11 v7.ini` puis `boot`, `hp(0,0)nunix`, Ctrl-D, `root`/`root`.
Sortie : `sync`, Ctrl-E, `exit`.

## Teste / non teste
QEMU, UEFI et BIOS, 1 Go, 1 CPU : V6 et V7 jusqu'a `ls`. Parallels : ISO V6, demarrage et saisie au clavier au prompt.
Non teste : V7 sous Parallels, materiel reel, cle USB, Secure Boot.

## Licences
UNIX V6/V7 : licence SCO, usage non commercial (LICENCE-UNIX.txt). Linux, BusyBox, GRUB : GPL. SIMH : MIT.
