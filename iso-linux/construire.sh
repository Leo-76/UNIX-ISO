#!/bin/sh
# Dans un conteneur debian:trixie amd64, /w = dossier linux/
set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends linux-image-amd64 busybox-static grub-pc-bin grub-efi-amd64-bin grub-common grub2-common xorriso mtools cpio kmod xz-utils >/dev/null 2>&1
K=$(ls /lib/modules | head -1)
dpkg-query -W -f='${Package} ${Version}\n' "linux-image-$K" busybox-static grub-common > /w/sortie/PAQUETS.txt
for v in 6 7; do
  r=/tmp/r$v; p=/tmp/p$v; mkdir -p $r/bin $r/proc $r/sys $r/dev $r/tmp $r/opt/unix $r/lib/modules/$K $p/boot/grub
  cp /usr/bin/busybox $r/bin/; for a in sh mount modprobe ls cat echo setsid cttyhack sleep clear stty poweroff reboot sync dmesg; do ln -s busybox $r/bin/$a; done
  S=/lib/modules/$K
  (cd $S && find kernel/drivers/usb/host kernel/drivers/usb/core kernel/drivers/usb/common kernel/drivers/hid kernel/drivers/input -name '*.ko*' 2>/dev/null) | while read m; do mkdir -p $r$S/$(dirname $m); cp $S/$m $r$S/$m; done
  cp $S/modules.order $S/modules.builtin* $r$S/; depmod -b $r $K
  cp /w/in/pdp11.linux-x86_64 $r/bin/pdp11; chmod 755 $r/bin/pdp11
  cp /w/in/v$v.ini $r/opt/unix/
  if [ $v = 6 ]; then cp /w/in/v6.dsk $r/opt/unix/; aide="pdp11 /opt/unix/v6.ini   puis @rkunix , login root . Sortie : sync, Ctrl-E, exit"
  else cp /w/in/v7-rp06-0.disk $r/opt/unix/; aide="pdp11 /opt/unix/v7.ini   puis boot , : hp(0,0)nunix , Ctrl-D , root/root . Sortie : sync, Ctrl-E, exit"; fi
  cat > $r/init <<I
#!/bin/sh
export PATH=/bin
mount -t proc proc /proc; mount -t sysfs sys /sys; mount -t devtmpfs dev /dev
echo 1 > /proc/sys/kernel/printk
for m in xhci_pci ehci_pci uhci_hcd ohci_pci usbhid hid_generic atkbd psmouse; do modprobe \$m 2>/dev/null; done
sleep 2
echo
echo "UNIX V$v sous SIMH, base Linux. Au prompt # :"
echo "  $aide"
echo
cd /opt/unix
while true; do setsid cttyhack sh; done
I
  chmod 755 $r/init
  cp /boot/vmlinuz-$K $p/boot/vmlinuz
  (cd $r && find . | cpio -o -H newc --quiet | xz -T0 -6 --check=crc32) > $p/boot/initrd.img
  printf 'set timeout=3\nset default=0\nmenuentry "UNIX V%s (SIMH, Linux)" {\n  linux /boot/vmlinuz console=ttyS0 console=tty0 quiet\n  initrd /boot/initrd.img\n}\n' $v > $p/boot/grub/grub.cfg
  cp /w/in/LICENCE-UNIX.txt $p/
  echo "unix-v$v-linux-0.1-2026-11-28" > $p/version
  printf 'UNIX V%s 0.1 (PRIVE) : PDP-11 sous SIMH 3.9-0 sur un noyau Linux de Debian 13. Racine en memoire, rien n est conserve.\n' $v > $p/README
  printf 'CD-ROM, BIOS ou UEFI (Secure Boot non). Au prompt # :\n  %s\n' "$aide" > $p/INSTALL
  printf '0.1. Non teste : materiel reel, Parallels, USB.\n' > $p/RELNOTES
  { echo "UNIX : licence SCO non commerciale (LICENCE-UNIX.txt). SIMH : MIT. Linux, BusyBox, GRUB : GPL."; echo "Sources des paquets Debian suivants : https://sources.debian.org/ et https://snapshot.debian.org/"; cat /w/sortie/PAQUETS.txt; } > $p/COPYRIGHT
  grub-mkrescue -o /w/sortie/UNIX-V$v-Linux-0.1-CD-2026-11-28.iso $p -- -volid UNIX_V${v}_LINUX >/tmp/g.log 2>&1 || { cat /tmp/g.log; exit 1; }
done
cd /w/sortie; sha256sum *.iso > SHA256SUMS; ls -l; cat PAQUETS.txt
