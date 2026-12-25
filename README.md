# Android Device tree for the Realme 8 (`nashc`)

```
#
# SPDX-FileCopyrightText: 2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
```

## Building PixelOS

This branch is for PixelOS `sixteen-qpr2` (Android 16). The local manifest in
this repository fetches everything else the device needs.

```bash
repo init -u https://github.com/PixelOS-AOSP/android_manifest.git -b sixteen-qpr2 --git-lfs

mkdir -p .repo/local_manifests
curl -fL https://raw.githubusercontent.com/yadavnikhil03/android_device_realme_nashc-A16/pixelos/local_manifests/nashc.xml \
    -o .repo/local_manifests/nashc.xml

repo sync -c -j$(nproc) --no-clone-bundle --no-tags

source build/envsetup.sh
breakfast nashc
m pixelos
```

`vendor/realme/nashc` ships firmware images, including a patched bootloader
(`lk.img`), and the OTA package flashes them. Review them before distributing
builds.

## Memory

The kernel uses Simple LMK instead of PSI, so `ro.lmk.*` properties have no
effect. Low memory behaviour is controlled by `init/fstab.zram`, the VM settings
in `init/init.mt6785.power.rc` and the kernel defconfig.
