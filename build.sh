#!/bin/bash
set -e
cd "$(dirname "$0")"
VERSION=2.8
echo "== KnightOS $VERSION =="
sudo cp rootfs/boot/vmlinuz-lts iso/boot/vmlinuz
sudo cp initramfs-knight iso/boot/initramfs
sudo mksquashfs rootfs iso/boot/rootfs.squashfs -noappend -comp zstd -Xcompression-level 15
sudo grub-mkrescue -o KnightOS-$VERSION.iso iso -- -volid "KNIGHTOS28"
sha256sum KnightOS-$VERSION.iso > KnightOS-$VERSION.iso.sha256
echo "$VERSION" > VERSION
ls -lh KnightOS-$VERSION.iso
echo BUILD-OK
