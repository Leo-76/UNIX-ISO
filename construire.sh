#!/bin/sh
# construire.sh : à exécuter DANS un conteneur Alpine 3.22 x86_64 (voir LISEZMOI.md). Produit UNIX-V6-QEMU.iso et UNIX-V7-QEMU.iso dans /out.
# Entrées : /in/V6/disques/unix-v6-amelioree.dsk, /in/V7/disques/v7-rp06-0.disk.bz2, /src/init-v6, /src/init-v7.
set -eu
apk add --no-cache build-base git linux-virt xorriso syslinux busybox-static cpio bzip2 gzip >/tmp/apk.log 2>&1 || { cat /tmp/apk.log; exit 1; }
K=$(ls /boot/vmlinuz-virt); CFG=$(ls /boot/config-*-virt)
for o in CONFIG_VT CONFIG_VGA_CONSOLE CONFIG_VT_CONSOLE CONFIG_KEYBOARD_ATKBD CONFIG_SERIO_I8042 CONFIG_DEVTMPFS CONFIG_BLK_DEV_INITRD CONFIG_RD_GZIP CONFIG_TMPFS; do
  grep -q "^$o=y" "$CFG" || { echo "ERREUR : $o n'est pas intégré au noyau (ni y)"; grep "^$o" "$CFG" || true; exit 1; }
done
echo "noyau : $K ; options de console et d'initramfs intégrées : ok"
git clone -q --depth 1 --branch v3.9-0 https://github.com/simh/simh.git /simh
( cd /simh && make pdp11 LDFLAGS=-static >/tmp/simh-make.log 2>&1 ) || { tail -20 /tmp/simh-make.log; exit 1; }
file /simh/BIN/pdp11 | grep -q "statically linked" || { echo "ERREUR : SIMH n'est pas statique"; exit 1; }
echo "SIMH 3.9 compilé (statique) : $(ls -l /simh/BIN/pdp11 | awk '{print $5}') octets"
mkdir -p /out
construire() {  # $1 = V6|V7
  v=$1; R=/tmp/root-$v; I=/tmp/iso-$v
  mkdir -p $R/bin $R/disques $R/proc $R/sys $R/dev $R/tmp $R/work $I/boot/isolinux $I/autre
  cp /bin/busybox.static $R/bin/busybox; chmod 755 $R/bin/busybox
  for a in sh mount mkdir cp cat clear printf echo sync poweroff bunzip2 setsid ls; do ln -sf busybox $R/bin/$a; done
  cp /simh/BIN/pdp11 $R/bin/pdp11
  if [ "$v" = V6 ]; then cp /in/V6/disques/unix-v6-amelioree.dsk $R/disques/; cp /src/init-v6 $R/init
  else cp /in/V7/disques/v7-rp06-0.disk.bz2 $R/disques/; cp /src/init-v7 $R/init; fi
  chmod 755 $R/init
  ( cd $R && find . | cpio -o -H newc 2>/dev/null | gzip -9 > $I/initrd.gz )
  cp "$K" $I/boot/vmlinuz; mv $I/initrd.gz $I/boot/initrd.gz
  cp /usr/share/syslinux/isolinux.bin /usr/share/syslinux/ldlinux.c32 $I/boot/isolinux/
  cat > $I/boot/isolinux/isolinux.cfg <<'CFG'
DEFAULT unix
PROMPT 0
TIMEOUT 10
LABEL unix
  KERNEL /boot/vmlinuz
  INITRD /boot/initrd.gz
  APPEND console=ttyS0,115200 console=tty0 quiet loglevel=3
CFG
  # archive du système : SIMH pour Linux (statique) + disques + lanceur, utilisable sur n'importe quel Linux x86_64
  vl=$(echo $v | tr 'A-Z' 'a-z'); P=/tmp/pk-$v/unix-$vl-simh; mkdir -p $P/bin; cp /simh/BIN/pdp11 $P/bin/pdp11; cp -R /in/$v/disques /in/$v/lancer.sh /in/$v/LISEZMOI.txt /in/$v/LICENCE-UNIX.txt $P/
  tar -C /tmp/pk-$v -czf $I/unix-$vl-simh-linux86.tar.gz unix-$vl-simh
  cp /in/$v/LICENCE-UNIX.txt $I/autre/; cp /src/LISEZMOI-ISO-$v.txt $I/autre/LISEZMOI.txt
  xorriso -as mkisofs -quiet -R -J -V "UNIX_${v}_QEMU" -o /out/UNIX-$v-QEMU.iso \
    -b boot/isolinux/isolinux.bin -c boot/boot.cat -no-emul-boot -boot-load-size 4 -boot-info-table \
    -isohybrid-mbr /usr/share/syslinux/isohdpfx.bin $I 2>&1 | tail -3
  echo "ISO $v : $(ls -l /out/UNIX-$v-QEMU.iso | awk '{print $5}') octets"
}
construire V6
construire V7
