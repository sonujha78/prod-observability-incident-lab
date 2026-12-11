#!/usr/bin/env bash
# Fill a 200 MB virtual disk to about 90%. The real root disk is not filled.
set -euo pipefail
IMG=/var/tmp/labdisk.img
MNT=/mnt/labdisk
if ! mountpoint -q $MNT; then
  fallocate -l 200M $IMG
  mkfs.ext4 -q -F -m 0 $IMG
  mkdir -p $MNT
  mount -o loop $IMG $MNT
fi
avail=$(df --output=avail -B1M $MNT | tail -1)
fallocate -l $((avail * 90 / 100))M $MNT/app.log
df -h $MNT
