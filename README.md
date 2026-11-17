# UNIX V6 et V7 : ISO démarrables sous QEMU

Dépôt **privé**. Deux ISO (`UNIX-V6-QEMU.iso`, `UNIX-V7-QEMU.iso`) qui **démarrent sous QEMU** (PC x86_64) et lancent UNIX V6 ou V7 : QEMU démarre un mini-Linux (Alpine, noyau 6.12 « virt »), qui lance SIMH 3.9 (PDP-11), qui démarre le système. Le PC ne voit que Linux ; V6 et V7 tournent dans l'émulateur.
Les ISO sont dans les **Releases** du dépôt, pas dans le code.

![V6 démarré depuis l'ISO sous QEMU](captures/01-v6-iso-qemu.png)
![V7 démarré depuis l'ISO sous QEMU](captures/02-v7-iso-qemu.png)

*Captures réelles de l'écran de la VM QEMU (commande `screendump` du moniteur QEMU), pas des dessins.*

## Organisation de chaque ISO (modèle : l'ISO V7/x86 de Nordier)
```
boot/                          chargeur isolinux, noyau Linux (vmlinuz), initramfs (initrd.gz), boot.cat (El Torito)
unix-v6-simh-linux86.tar.gz    le système : SIMH 3.9 pour Linux x86_64 (statique), disques, lanceur, licence  (v7 : unix-v7-simh-linux86.tar.gz)
autre/                         LISEZMOI.txt et la licence Caldera
```
Pas de `boot.img` : chez Nordier c'est une disquette de 1,44 Mo qui contient le noyau de V7 (56 Ko) ; un noyau Linux fait 12 Mo et ne tient pas dans une disquette, donc on démarre avec `isolinux` directement.

## Lancer
```
qemu-system-x86_64 -accel hvf -cpu Haswell -m 512 -cdrom UNIX-V6-QEMU.iso -boot d -nic none      # Mac Intel
```
- **V6** : au prompt `@` taper `rkunix`, puis login `root`.
- **V7** : après « Disabling XQ » taper `boot`, au `:` taper `hp(0,0)nunix`, au `#` Ctrl-D, puis login `root`, mot de passe `root`.
- `sh /Users/stanley/QEMU-LANCEUR/qemu.sh` (dépôt `QEMU-Lanceur`) peut les lancer une fois ajoutés à `images.conf` (non fait).

## Construire (dans Alpine 3.22 x86_64, via Docker)
`construire.sh` est exécuté dans un conteneur : il compile SIMH 3.9 (tag `v3.9-0`, statique), fabrique un initramfs (busybox statique, `init-v6` / `init-v7`), l'archive du système et l'ISO avec `xorriso` et `syslinux`.
```
docker run --rm --platform linux/amd64 -v DOSSIER_DES_VOLUMES:/in:ro -v $PWD:/src:ro -v $PWD/sortie:/out alpine:3.22 sh /src/construire.sh
```
`/in` = les volumes V6 et V7 (`V6/disques/unix-v6-amelioree.dsk`, `V7/disques/v7-rp06-0.disk.bz2`), voir les Releases `v6-volumes-dmg-iso-tar` (UNIX-V6) et `v7-volumes-dmg-iso-tar` (UNIX-V7-SIMH).

## Ce qui est vérifié (17 novembre 2026, QEMU 11.1.2 MacPorts, iMac Intel, `-accel hvf -cpu Haswell`, sans fenêtre)
- **V6** depuis l'ISO final : démarrage Linux, SIMH, `@`, `rkunix`, login `root`, `ls`, `who` (captures par `screendump`).
- **V7** depuis l'ISO final : `boot`, `hp(0,0)nunix`, `mem = 2020544`, Ctrl-D, login `root`, `ls`, `who`.
- **Sortie propre** (`sync`, Ctrl-E, `q`) : SIMH s'arrête puis la VM s'éteint, QEMU se termine avec le code 0 (V6 et V7).
- Les touches ont été envoyées par le moniteur QEMU (`sendkey`), pas par un clavier réel.

![V6 : Ctrl-E, Simulation stopped](captures/03-v6-ctrl-e.png)
![V7 : Ctrl-E, Simulation stopped](captures/04-v7-ctrl-e.png)

## Limites
- **Rien n'est sauvegardé** : le disque est copié (V6) ou décompressé (V7, 174 Mo) en mémoire à chaque démarrage et jeté à l'arrêt. Pour en sortir, fermer la fenêtre QEMU.
- **Ctrl-E de SIMH (arrêt propre) : corrigé le 17 novembre 2026.** Cause : SIMH règle le caractère d'interruption du terminal sur Ctrl-E et compte sur le terminal pour lui envoyer un signal ; mon `init` le lançait sans **terminal de contrôle**, donc Ctrl-E était avalé. Correction : `setsid -c /bin/pdp11 ...` dans `init-v6` et `init-v7`. Vérifié : `sync`, Ctrl-E, `q` arrêtent SIMH puis éteignent la VM (QEMU se termine avec le code 0), pour V6 et pour V7.
- **Non testé** : la fenêtre graphique `cocoa`, les accélérations autres que `hvf`, un autre QEMU, un vrai clavier, un démarrage sur matériel réel, la disposition de clavier autre que US.
- Pas de réseau (`-nic none`). Mot de passe `root` de V7 : `root` (machine sans réseau).
- Licences : SIMH MIT, Linux GPL, Alpine/busybox (GPL), logiciel UNIX V6/V7 Caldera. Les sources GPL de ces composants sont celles d'Alpine ; elles ne sont pas redistribuées ici en plus des binaires : à régler avant tout partage hors de ce dépôt privé.
