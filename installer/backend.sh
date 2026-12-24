#!/bin/sh
# backend KnightOS : appele par l'interface graphique
# Usage : DISK=/dev/sda KNIGHT_CONFIRM=1 backend.sh
set -e
DISK="${DISK:?disque manquant}"
echo "ETAPE 1/4 Preparation du disque $DISK"
if [ "$SIMULATE" = "1" ]; then
  for i in 1 2 3 4; do echo "ETAPE $i/4 Simulation..."; sleep 1; done
  echo "TERMINE simulation OK"; exit 0
fi
[ "$KNIGHT_CONFIRM" = "1" ] || { echo "ERREUR confirmation manquante"; exit 1; }
[ -b "$DISK" ] || { echo "ERREUR $DISK pas un disque"; exit 1; }
echo "ETAPE 2/4 Partitionnement et copie du systeme"
echo y | BOOTLOADER=grub /sbin/setup-disk -m sys -k lts -s 2048 -v "$DISK"
echo "ETAPE 3/4 Systeme copie"
echo "ETAPE 4/4 Finalisation"
echo "TERMINE installation OK"
