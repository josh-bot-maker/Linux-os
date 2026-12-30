# Sauvegarde du rootfs

A faire des le retour du Codespace, avant tout build.

## 1. Archiver (rootfs + iso + initramfs)
```bash
sudo tar --zstd -cf /tmp/knightos-backup.tar.zst \
  --exclude=rootfs/proc --exclude=rootfs/dev \
  --exclude=rootfs/sys --exclude=rootfs/run --exclude=rootfs/tmp \
  rootfs iso initramfs-knight
ls -lh /tmp/knightos-backup.tar.zst
```

## 2. Decouper si plus de 2 Gio (limite des assets GitHub)
```bash
split -b 1900M /tmp/knightos-backup.tar.zst /tmp/knightos-backup.tar.zst.part-
ls -lh /tmp/knightos-backup*
```

## 3. Envoyer dans une Release GitHub
```bash
gh release create backup-3.2.0 /tmp/knightos-backup.tar.zst.part-* \
  --title "Sauvegarde rootfs 3.2.0" --notes "Ne pas supprimer"
```

## Restaurer un jour
```bash
cat knightos-backup.tar.zst.part-* > knightos-backup.tar.zst
sudo tar --zstd -xf knightos-backup.tar.zst
```
