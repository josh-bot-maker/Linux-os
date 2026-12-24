#!/bin/bash
set -e
cd "$(dirname "$0")"
VERSION=2.7
echo "== KnightOS $VERSION =="
sudo cp rootfs/boot/vmlinuz-lts iso/boot/vmlinuz
sudo cp rootfs/boot/initramfs-lts iso/boot/initramfs
sudo mksquashfs rootfs iso/boot/rootfs.squashfs -noappend -comp xz
sudo grub-mkrescue -o KnightOS-$VERSION.iso iso -- -volid "KNIGHTOS27"
sha256sum KnightOS-$VERSION.iso > KnightOS-$VERSION.iso.sha256
echo "$VERSION" > VERSION
ls -lh KnightOS-$VERSION.iso
echo BUILD-OK
