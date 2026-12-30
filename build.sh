#!/bin/bash
set -e
cd "$(dirname "$0")"
VERSION=3.2.0
echo "== KnightOS $VERSION =="
cp .jwmrc rootfs/home/knight/.jwmrc
cp -r overlay/home/knight/. rootfs/home/knight/
sudo cp -r overlay/etc/. rootfs/etc/
sudo cp -r overlay/usr/. rootfs/usr/
sudo chmod 600 rootfs/etc/NetworkManager/system-connections/*.nmconnection
sudo cp rootfs/boot/vmlinuz-lts iso/boot/vmlinuz
sudo cp initramfs-knight iso/boot/initramfs
sudo mkdir -p rootfs/etc/knightos && sudo cp knightos.pub rootfs/etc/knightos/minisign.pub
sudo cp scripts/knight-update scripts/knight-install scripts/knight-update-gui scripts/knight-win scripts/knight-win-menu rootfs/usr/local/bin/ && sudo chmod +x rootfs/usr/local/bin/knight-*
sudo mkdir -p rootfs/usr/share/knightos && sudo cp VERSION rootfs/usr/share/knightos/VERSION
if [ ! -d rootfs/home/knight/.knightos-wine/drive_c ]; then
  echo "== Creation prefixe Wine =="
  sudo mount --bind /proc rootfs/proc
  sudo mount --bind /dev rootfs/dev
  sudo chroot rootfs su knight -s /bin/sh -c 'export HOME=/home/knight WINEPREFIX=/home/knight/.knightos-wine WINEDLLOVERRIDES="mscoree,mshtml=" WINEDEBUG=-all; wineboot --init; wineserver -w' || true
  sudo umount rootfs/proc rootfs/dev
fi
sudo mksquashfs rootfs iso/boot/rootfs.squashfs -noappend -comp zstd -Xcompression-level 15
sudo grub-mkrescue -o KnightOS-$VERSION.iso iso -- -volid "KNIGHTOS310"
sha256sum KnightOS-$VERSION.iso > KnightOS-$VERSION.iso.sha256
echo "$VERSION" > VERSION
cp .jwmrc rootfs/home/knight/.jwmrc
ls -lh KnightOS-$VERSION.iso
echo BUILD-OK
cp .jwmrc rootfs/home/knight/.jwmrc
