# Realme 8 (`nashc`) device tree for Android 16

This branch builds **PixelOS `sixteen-qpr2`**.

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
| `device/realme/nashc` | Device tree (this repository) | [yadavnikhil03/android_device_realme_nashc-A16](https://github.com/yadavnikhil03/android_device_realme_nashc-A16/tree/pixelos) | `pixelos` |
| `device/mediatek/sepolicy_vndr` | MediaTek SELinux policy | [pradeepdhibar/android_device_mediatek_sepolicy_vndr](https://github.com/pradeepdhibar/android_device_mediatek_sepolicy_vndr/tree/7d480d2b805193237fd37722562b2cfc96e4183e) | `7d480d2` |
| `hardware/lineage/interfaces` | LineageOS HALs, with the old LiveDisplay interfaces | [pradeepdhibar/android_hardware_lineage_interfaces](https://github.com/pradeepdhibar/android_hardware_lineage_interfaces/tree/7210a243032830d1af22128c3ae1076ab8f1ff23) | `7210a24` |
| `hardware/lineage/livedisplay` | LiveDisplay headers | [LineageOS/android_hardware_lineage_livedisplay](https://github.com/LineageOS/android_hardware_lineage_livedisplay/tree/05bbbfd180bf8c02b6fb81a7e4b8057868f6e4ba) | `05bbbfd` |
| `hardware/mediatek` | MediaTek HALs | [pradeepdhibar/android_hardware_mediatek](https://github.com/pradeepdhibar/android_hardware_mediatek/tree/39f7bb85f15a4bda44b0dcf0b08d969c145030f7) | `39f7bb8` |
| `hardware/oplus` | Oplus HALs | [pradeepdhibar/android_hardware_oplus](https://github.com/pradeepdhibar/android_hardware_oplus/tree/228802a00ed97f800cdf07e5c33cc90a3b76aa84) | `228802a` |
| `kernel/realme/nashc` | Kernel 4.19 | [pradeepdhibar/android_kernel_realme_nashc](https://github.com/pradeepdhibar/android_kernel_realme_nashc/tree/0e97544f72b2601687a07b5e43a5b35fb3bdf929) | `0e97544` |
| `vendor/realme/nashc` | Proprietary files and firmware | [pradeepdhibar/android_vendor_realme_nashc](https://github.com/pradeepdhibar/android_vendor_realme_nashc/tree/a92605f1be92e6535d0421f40d4740da8e8e5219) | `a92605f` |

PixelOS uses its own framework. The kernel provides the system calls it needs,
and `telephony-compat` in this repository provides `TelephonyMetrics` for the
MediaTek IMS files. Do not use an older kernel commit.

## Quick start

You need a 64-bit Linux computer (Ubuntu 22.04 or newer), about 300 GB of free
SSD space and preferably 32 GB of RAM or more.

**1. Install Git and tell it who you are.** Skip this if you have used Git on
this computer.

```bash
sudo apt install git curl
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

**2. Run the setup script.** It installs the build tools, downloads PixelOS, puts
the device, kernel, vendor and hardware trees in the right folders and checks
them.

```bash
curl -fLO https://raw.githubusercontent.com/yadavnikhil03/android_device_realme_nashc-A16/pixelos/setup-pixelos.sh
bash setup-pixelos.sh
```

**3. Build.**

```bash
cd ~/android/pixelos
source build/envsetup.sh
breakfast nashc
m pixelos
```

The finished zip is in `out/target/product/nashc/`. Read
[Before flashing](#before-flashing) before you install it.

If the download stops, run the script again and it continues. To use another
folder, add it to the end: `bash setup-pixelos.sh /path/to/folder`. To start the
build automatically after the download, add `--build`.

## Manual setup

These steps do the same as the script.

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
mkdir -p ~/android/pixelos
cd ~/android/pixelos
repo init -u https://github.com/PixelOS-AOSP/android_manifest.git -b sixteen-qpr2 --git-lfs

mkdir -p .repo/local_manifests
curl -fL https://raw.githubusercontent.com/yadavnikhil03/android_device_realme_nashc-A16/pixelos/local_manifests/nashc.xml \
    -o .repo/local_manifests/nashc.xml

repo sync -c -j$(nproc) --no-clone-bundle --no-tags
```

### 3. Build

```bash
source build/envsetup.sh
breakfast nashc
m pixelos
```

The finished zip is in `out/target/product/nashc/`.

If the build runs out of memory, limit the number of jobs, for example
`m pixelos -j6`.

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
- [PixelOS](https://github.com/PixelOS-AOSP)

## License

```
#
# SPDX-FileCopyrightText: 2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
```
