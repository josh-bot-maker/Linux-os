#!/bin/sh
set -e
exec 2>/dev/ttyS0; set -x
DISK="${DISK:?disque manquant}"
KUSER="${KUSER:-knight}"; KPASS="${KPASS:-}"
KB="${KB:-fr}"; TZNAME="${TZNAME:-Africa/Douala}"
echo "ETAPE 1/4 Preparation du disque $DISK"
if [ "$SIMULATE" = "1" ]; then
  for i in 1 2 3 4; do echo "ETAPE $i/4 Simulation..."; sleep 1; done
  echo "TERMINE simulation OK"; exit 0
fi
[ "$KNIGHT_CONFIRM" = "1" ] || { echo "ERREUR confirmation manquante"; exit 1; }
[ -b "$DISK" ] || { echo "ERREUR $DISK pas un disque"; exit 1; }
appliquer() {
  mkdir -p "$1/etc/X11/xorg.conf.d"
  printf 'Section "InputClass"\n Identifier "keyboard"\n MatchIsKeyboard "on"\n Option "XkbLayout" "%s"\nEndSection\n' "$KB" > "$1/etc/X11/xorg.conf.d/00-keyboard.conf"
  ln -sf "/usr/share/zoneinfo/$TZNAME" "$1/etc/localtime"
  echo "$TZNAME" > "$1/etc/timezone"
}
compte(){ chroot /mnt/knight /bin/sh -c "id $KUSER 2>/dev/null || adduser -D -h /home/$KUSER -s /bin/sh $KUSER; addgroup $KUSER wheel; addgroup $KUSER audio; addgroup $KUSER video" 2>/dev/null; [ -n "$KPASS" ] && echo "$KUSER:$KPASS" | chroot /mnt/knight chpasswd; [ "$KUSER" != knight ] && cp -a /mnt/knight/home/knight/. /mnt/knight/home/$KUSER/ 2>/dev/null; chown -R 1000:1000 /mnt/knight/home/$KUSER 2>/dev/null; true; }
echo "ETAPE 2/4 Partitionnement et copie du systeme"
dd if=/dev/zero of="$DISK" bs=1M count=10 2>/dev/null
printf 'o\nn\np\n1\n\n\na\n1\nw\n' | fdisk "$DISK" >/dev/null 2>&1
sleep 2; mdev -s 2>/dev/null || true
case "$DISK" in *nvme*|*mmcblk*) P1="${DISK}p1";; *) P1="${DISK}1";; esac
mkfs.ext4 -F -L KnightOS "$P1" >/dev/null
mkdir -p /mnt/knight; mount "$P1" /mnt/knight
modprobe isofs 2>/dev/null; modprobe squashfs 2>/dev/null; mkdir -p /mnt/cdrom2
for d in /dev/sr0 /dev/cdrom /dev/sr1; do mount -t iso9660 -o ro $d /mnt/cdrom2 2>/dev/null && break; done
SQ=/mnt/cdrom2/boot/rootfs.squashfs
[ -f "$SQ" ] || SQ=$(find /mnt /media -name rootfs.squashfs 2>/dev/null | head -1)
[ -n "$SQ" ] || { echo "ERREUR squashfs introuvable"; exit 1; }
unsquashfs -f -d /mnt/knight "$SQ" >/dev/null
echo "ETAPE 3/4 Systeme copie"
mkdir -p /mnt/knight/proc /mnt/knight/sys /mnt/knight/dev /mnt/knight/run /mnt/knight/tmp
UUID=$(blkid "$P1" | sed -n 's/.*UUID="\([^"]*\)".*/\1/p')
echo "UUID=$UUID / ext4 defaults 0 1" > /mnt/knight/etc/fstab
mkdir -p /mnt/knight/boot/grub
cat > /mnt/knight/boot/grub/grub.cfg <<EOF
set timeout=3
menuentry "KnightOS" {
  search --no-floppy --fs-uuid --set=root $UUID
  linux /boot/vmlinuz-lts root=UUID=$UUID rootfstype=ext4 modules=ext4,sd-mod,usb-storage quiet
  initrd /boot/initramfs-lts
}
EOF
grub-install --target=i386-pc --boot-directory=/mnt/knight/boot --no-floppy "$DISK"
appliquer /mnt/knight; compte
rm -f /mnt/knight/home/*/Desktop/knight-installer.desktop /mnt/knight/usr/share/applications/knight-installer.desktop /mnt/knight/usr/share/applications/knight-install.desktop
rm -rf /mnt/knight/usr/share/knight-installer /mnt/knight/usr/local/bin/knight-installer
rm -f /mnt/knight/etc/lightdm/lightdm.conf.d/50-knight-autologin.conf
printf '[greeter]\nbackground=/usr/share/wallpapers/knight.jpeg\ntheme-name=Adwaita-dark\nicon-theme-name=Papirus\nfont-name=Sans 11\n' > /mnt/knight/etc/lightdm/lightdm-gtk-greeter.conf
grep -q "^$KUSER:[!*]:" /mnt/knight/etc/shadow && echo "$KUSER:knight" | chroot /mnt/knight chpasswd
[ -n "$KPASS" ] && printf 'permit persist :wheel\n' > /mnt/knight/etc/doas.conf
echo "ETAPE 4/4 Finalisation"
sync; umount /mnt/knight
echo "TERMINE installation OK"
