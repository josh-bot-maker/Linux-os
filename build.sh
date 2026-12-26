#!/bin/bash
set -e
cd "$(dirname "$0")"
VERSION=3.0
echo "== KnightOS $VERSION =="
cp .jwmrc rootfs/home/knight/.jwmrc
cp -r overlay/home/knight/. rootfs/home/knight/
sudo cp rootfs/boot/vmlinuz-lts iso/boot/vmlinuz
sudo cp initramfs-knight iso/boot/initramfs
sudo mksquashfs rootfs iso/boot/rootfs.squashfs -noappend -comp zstd -Xcompression-level 15
sudo grub-mkrescue -o KnightOS-$VERSION.iso iso -- -volid "KNIGHTOS30"
sha256sum KnightOS-$VERSION.iso > KnightOS-$VERSION.iso.sha256
echo "$VERSION" > VERSION
cp .jwmrc rootfs/home/knight/.jwmrc
ls -lh KnightOS-$VERSION.iso
echo BUILD-OK
cp .jwmrc rootfs/home/knight/.jwmrc
