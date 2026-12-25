# Android Device tree for the Realme 8 (`nashc`)

```
#
# SPDX-FileCopyrightText: 2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
```

## Building

This tree does not work on top of unmodified LineageOS 23.2 sources. It needs
the matching kernel, vendor, `hardware/*`, `sepolicy_vndr` and framework forks
listed in [android_nashc_manifest](https://github.com/pradeepdhibar/android_nashc_manifest/tree/lineage-23.2).

For example, the MediaTek IMS blobs use `TelephonyMetrics`, which no longer
exists in the stock `frameworks/opt/telephony`.

That manifest also pins its own `device/realme/nashc`. Point that entry at this
repository to build this tree.

`vendor/realme/nashc` ships firmware images, including a patched bootloader
(`lk.img`), and the OTA package flashes them. Review them before distributing
builds.

## Memory

The kernel uses Simple LMK instead of PSI, so `ro.lmk.*` properties have no
effect. Low memory behaviour is controlled by `init/fstab.zram`, the VM settings
in `init/init.mt6785.power.rc` and the kernel defconfig.
