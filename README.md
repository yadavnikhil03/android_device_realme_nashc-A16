# Realme 8 (`nashc`) device tree for Android 16

This branch builds **LineageOS 23.2**.

| Branch | ROM |
| --- | --- |
| [`lineage-23.2-nashc`](https://github.com/yadavnikhil03/android_device_realme_nashc-A16/tree/lineage-23.2-nashc) | LineageOS 23.2 |
| [`pixelos`](https://github.com/yadavnikhil03/android_device_realme_nashc-A16/tree/pixelos) | PixelOS `sixteen-qpr2` |

## Device

| | |
| --- | --- |
| Model | Realme 8 4G (RMX3085). Not for the Realme 8 5G or 8 Pro |
| SoC | MediaTek Helio G95 (MT6785), 2x Cortex-A76 and 6x Cortex-A55 |
| GPU | Mali-G76 |
| RAM | 4, 6 or 8 GB |
| Display | 6.4" AMOLED, 1080x2400 |
| Battery | 5000 mAh, 30 W charging |
| Launch version | Android 11 |

## Sources

The local manifest in this repository downloads all of these on top of the ROM
source. There is nothing to clone by hand.

| Path | Purpose | Repository | Revision |
| --- | --- | --- | --- |
| `frameworks/base` | Framework | [pradeepdhibar/android_frameworks_base](https://github.com/pradeepdhibar/android_frameworks_base/tree/31f0542775f92af3977170c28253bd9b0a275b3c) | `31f0542` |
| `frameworks/native` | Native framework, adapted to kernel 4.19 | [pradeepdhibar/android_frameworks_native](https://github.com/pradeepdhibar/android_frameworks_native/tree/e2ce5590fc530fc3706f88df6d915b0bb3f854fb) | `e2ce559` |
| `external/selinux` | libselinux, adapted to kernel 4.19 | [pradeepdhibar/android_external_selinux](https://github.com/pradeepdhibar/android_external_selinux/tree/577dbf140d1702f80e7293b517610245f8e75fc5) | `577dbf1` |
| `system/netd` | netd, adapted to kernel 4.19 | [pradeepdhibar/android_system_netd](https://github.com/pradeepdhibar/android_system_netd/tree/a0e97b7a3e5d32d2dd5c97aa0f1bb46767ac77b6) | `a0e97b7` |
| `device/mediatek/sepolicy_vndr` | MediaTek SELinux policy | [pradeepdhibar/android_device_mediatek_sepolicy_vndr](https://github.com/pradeepdhibar/android_device_mediatek_sepolicy_vndr/tree/7d480d2b805193237fd37722562b2cfc96e4183e) | `7d480d2` |
| `device/realme/nashc` | Device tree (this repository) | [yadavnikhil03/android_device_realme_nashc-A16](https://github.com/yadavnikhil03/android_device_realme_nashc-A16/tree/lineage-23.2-nashc) | `lineage-23.2-nashc` |
| `frameworks/opt/telephony` | Telephony, with `TelephonyMetrics` for MediaTek IMS | [pradeepdhibar/android_frameworks_opt_telephony](https://github.com/pradeepdhibar/android_frameworks_opt_telephony/tree/80b5663364c7c704e461829f91fcc34bef3a17f7) | `80b5663` |
| `hardware/lineage/interfaces` | LineageOS HALs, with the old LiveDisplay interfaces | [pradeepdhibar/android_hardware_lineage_interfaces](https://github.com/pradeepdhibar/android_hardware_lineage_interfaces/tree/7210a243032830d1af22128c3ae1076ab8f1ff23) | `7210a24` |
| `hardware/mediatek` | MediaTek HALs | [pradeepdhibar/android_hardware_mediatek](https://github.com/pradeepdhibar/android_hardware_mediatek/tree/39f7bb85f15a4bda44b0dcf0b08d969c145030f7) | `39f7bb8` |
| `hardware/oplus` | Oplus HALs | [pradeepdhibar/android_hardware_oplus](https://github.com/pradeepdhibar/android_hardware_oplus/tree/228802a00ed97f800cdf07e5c33cc90a3b76aa84) | `228802a` |
| `kernel/realme/nashc` | Kernel 4.19 | [pradeepdhibar/android_kernel_realme_nashc](https://github.com/pradeepdhibar/android_kernel_realme_nashc/tree/4fc865580cdadefc4b97bc7bb1ad96a503105477) | `4fc8655` |
| `vendor/realme/nashc` | Proprietary files and firmware | [pradeepdhibar/android_vendor_realme_nashc](https://github.com/pradeepdhibar/android_vendor_realme_nashc/tree/a92605f1be92e6535d0421f40d4740da8e8e5219) | `a92605f` |
| `hardware/lineage/livedisplay` | LiveDisplay headers | [LineageOS/android_hardware_lineage_livedisplay](https://github.com/LineageOS/android_hardware_lineage_livedisplay/tree/05bbbfd180bf8c02b6fb81a7e4b8057868f6e4ba) | `05bbbfd` |

The framework, netd and libselinux forks are pinned to fixed commits, while the
rest of LineageOS keeps moving. If a build fails in one of those projects after a
LineageOS update, the fork needs to be rebased.

## Building

### 1. Prepare the computer

Use 64-bit Linux, such as Ubuntu 22.04 or newer. Expect to need about 300 GB of
free SSD space. 32 GB of RAM or more is recommended, with swap if you have less
than 64 GB.

```bash
sudo apt install bc bison build-essential ccache curl flex g++-multilib \
    gcc-multilib git git-lfs gnupg gperf imagemagick lib32readline-dev \
    lib32z1-dev libdw-dev libelf-dev libgnutls28-dev libsdl1.2-dev libssl-dev \
    libxml2 libxml2-utils lz4 lzop pngcrush protobuf-compiler python3-protobuf \
    rsync schedtool squashfs-tools xsltproc zip zlib1g-dev

mkdir -p ~/bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo
export PATH="$HOME/bin:$PATH"

git config --global user.name "Your Name"
git config --global user.email "you@example.com"
git lfs install
```

### 2. Download the source

```bash
mkdir -p ~/android/lineage
cd ~/android/lineage
repo init -u https://github.com/LineageOS/android.git -b lineage-23.2 --git-lfs

mkdir -p .repo/local_manifests
curl -fL https://raw.githubusercontent.com/yadavnikhil03/android_device_realme_nashc-A16/lineage-23.2-nashc/local_manifests/nashc.xml \
    -o .repo/local_manifests/nashc.xml

repo sync -c -j$(nproc) --no-clone-bundle --no-tags
```

### 3. Build

```bash
source build/envsetup.sh
lunch lineage_nashc-bp4a-userdebug
mka bacon
```

The finished zip is in `out/target/product/nashc/`.

If the build runs out of memory, limit the number of jobs, for example
`mka bacon -j6`.

## Before flashing

> [!WARNING]
> The OTA zip also flashes firmware from `vendor/realme/nashc/radio`, including
> the preloader and a patched bootloader (`lk.img`). A bad image can brick the
> phone. Check these files before you flash or share a build.

- The bootloader must be unlocked.
- Back up your data. Coming from another ROM needs a data format.
- Have a way to restore the stock firmware.

## Proprietary files

The vendor repository already contains these, so extraction is not needed for a
normal build. `proprietary-files.txt` is based on `RMX3085_11.F.13` and
`proprietary-firmware.txt` on `RMX3085_11.F.12`. To update from a stock dump:

```bash
cd device/realme/nashc
./extract-files.py /path/to/dump
```

## Memory

zram is 75% of RAM, set in `init/fstab.zram`. The VM settings are in
`init/init.mt6785.power.rc`.

Low memory is handled by the userspace `lmkd` with PSI, configured by the
`ro.lmk.*` properties in `vendor.prop`. The Simple LMK options in the kernel
defconfig have no effect, because the kernel also enables `MEMCG` and `PSI`.

## Reporting problems

Include the ROM, the branch, your RAM size and a log. For build errors, send the
first error rather than the last lines. For problems on the phone:

```bash
adb logcat -b all -d > logcat.txt
adb shell su -c dmesg > dmesg.txt    # needs root
```

## Credits

- [pradeepdhibar](https://github.com/pradeepdhibar) for the Android 16 device,
  kernel, vendor and hardware trees
- [LineageOS](https://github.com/LineageOS) and the earlier nashc maintainers

## License

```
#
# SPDX-FileCopyrightText: 2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
```
