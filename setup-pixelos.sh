#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Downloads PixelOS and everything needed to build it for the Realme 8 (nashc).
# It is safe to run again: an interrupted download continues.

set -euo pipefail

ROM_URL="https://github.com/PixelOS-AOSP/android_manifest.git"
ROM_BRANCH="sixteen-qpr2"
DEVICE_MANIFEST_URL="https://raw.githubusercontent.com/yadavnikhil03/android_device_realme_nashc-A16/pixelos/local_manifests/nashc.xml"
REPO_TOOL_URL="https://storage.googleapis.com/git-repo-downloads/repo"
MIN_DISK_GB=300
MIN_RAM_GB=30

PACKAGES=(
    bc bison build-essential ccache curl flex g++-multilib gcc-multilib git
    git-lfs gnupg gperf imagemagick lib32readline-dev lib32z1-dev libdw-dev
    libelf-dev libgnutls28-dev libsdl1.2-dev libssl-dev libxml2 libxml2-utils
    lz4 lzop pngcrush protobuf-compiler python3 python3-protobuf rsync
    schedtool squashfs-tools xsltproc zip zlib1g-dev
)

usage() {
    cat <<EOF
Usage: bash setup-pixelos.sh [options] [folder]

Downloads the PixelOS source and the Realme 8 (nashc) trees into the folder.
The default folder is ~/android/pixelos.

Options:
  --build           Start the build when the download is complete
  --jobs N          Number of parallel downloads (default: up to 8)
  --skip-packages   Do not install packages
  -h, --help        Show this help
EOF
}

step() { printf '\n==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

BUILD=false
SKIP_PACKAGES=false
JOBS=""
TOP=""

while [ $# -gt 0 ]; do
    case "$1" in
        --build) BUILD=true ;;
        --skip-packages) SKIP_PACKAGES=true ;;
        --jobs)
            [ $# -ge 2 ] || die "--jobs needs a number"
            JOBS="$2"
            shift
            ;;
        -h|--help) usage; exit 0 ;;
        -*) usage >&2; die "Unknown option: $1" ;;
        *)
            [ -z "$TOP" ] || die "Only one folder can be given"
            TOP="$1"
            ;;
    esac
    shift
done

TOP="${TOP:-$HOME/android/pixelos}"

step "Checking this computer"
[ "$(uname -s)" = "Linux" ] || die "Android can only be built on Linux"
[ "$(uname -m)" = "x86_64" ] || die "A 64-bit x86 computer is required"
[ "$(id -u)" -ne 0 ] || die "Run this script as a normal user, not with sudo"

if [ -z "$JOBS" ]; then
    JOBS="$(nproc)"
    [ "$JOBS" -le 8 ] || JOBS=8
fi
[[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || die "--jobs needs a number above 0"

mkdir -p "$TOP"
TOP="$(cd "$TOP" && pwd)"
case "$TOP" in
    *[[:space:]]*) die "The folder path must not contain spaces: $TOP" ;;
esac
cd "$TOP"

if [ -d .repo/manifests ]; then
    CURRENT_URL="$(git -C .repo/manifests config --get remote.origin.url || true)"
    [ "${CURRENT_URL%.git}" = "${ROM_URL%.git}" ] ||
        die "$TOP already contains another source: $CURRENT_URL. Use a different folder"
else
    FREE_GB="$(df -Pk . | awk 'NR == 2 { print int($4 / 1024 / 1024) }')"
    [ "$FREE_GB" -ge "$MIN_DISK_GB" ] ||
        warn "Only $FREE_GB GB is free in $TOP. About $MIN_DISK_GB GB is needed"
fi

RAM_GB="$(awk '/^MemTotal:/ { print int($2 / 1024 / 1024) }' /proc/meminfo)"
[ "$RAM_GB" -ge "$MIN_RAM_GB" ] ||
    warn "This computer has $RAM_GB GB of RAM. The build may fail without a lot of swap"

if ! $SKIP_PACKAGES; then
    step "Installing packages"
    if command -v apt-get >/dev/null; then
        sudo apt-get update
        sudo apt-get install "${PACKAGES[@]}"
    else
        warn "apt was not found. Install these with your package manager: ${PACKAGES[*]}"
    fi
fi

for tool in git git-lfs curl python3; do
    command -v "$tool" >/dev/null || die "$tool is not installed"
done

if ! command -v repo >/dev/null; then
    step "Installing the repo tool in ~/bin"
    mkdir -p "$HOME/bin"
    curl -fL --retry 3 "$REPO_TOOL_URL" -o "$HOME/bin/repo.tmp"
    chmod a+x "$HOME/bin/repo.tmp"
    mv "$HOME/bin/repo.tmp" "$HOME/bin/repo"
    export PATH="$HOME/bin:$PATH"
fi

if ! git config --global user.name >/dev/null || ! git config --global user.email >/dev/null; then
    die "Git needs a name and email. Run these, then start the script again:
    git config --global user.name \"Your Name\"
    git config --global user.email \"you@example.com\""
fi

step "Preparing PixelOS $ROM_BRANCH in $TOP"
repo init -u "$ROM_URL" -b "$ROM_BRANCH" --git-lfs

step "Adding the Realme 8 trees"
MANIFEST=".repo/local_manifests/nashc.xml"
mkdir -p .repo/local_manifests
for other in .repo/local_manifests/*.xml; do
    [ -e "$other" ] && [ "$other" != "$MANIFEST" ] &&
        warn "$other is also used and may conflict with the Realme 8 trees"
done
curl -fL --retry 3 "$DEVICE_MANIFEST_URL" -o "$MANIFEST.tmp"
grep -q '</manifest>' "$MANIFEST.tmp" || die "The downloaded device manifest is incomplete"
mv "$MANIFEST.tmp" "$MANIFEST"

step "Downloading the source. This can take several hours"
SYNCED=false
for attempt in 1 2 3; do
    if repo sync -c -j"$JOBS" --no-clone-bundle --no-tags; then
        SYNCED=true
        break
    fi
    warn "Download attempt $attempt of 3 failed"
    [ "$attempt" -eq 3 ] || sleep 10
done
$SYNCED || die "The download failed. Read the error above, then run this script again to continue"

step "Checking the Realme 8 trees"
PROJECTS="$(python3 - "$MANIFEST" <<'EOF'
import sys
import xml.etree.ElementTree as ET

for project in ET.parse(sys.argv[1]).getroot().iter("project"):
    print(project.get("path"), project.get("revision"))
EOF
)" || die "Could not read $MANIFEST"
[ -n "$PROJECTS" ] || die "$MANIFEST does not list any trees"

FAILED=false
while read -r path revision; do
    if ! head="$(git -C "$path" rev-parse HEAD 2>/dev/null)"; then
        printf '  MISSING  %s\n' "$path"
        FAILED=true
    elif [[ "$revision" =~ ^[0-9a-f]{40}$ ]] && [ "$head" != "$revision" ]; then
        printf '  WRONG    %s\n' "$path"
        FAILED=true
    else
        printf '  OK       %s\n' "$path"
    fi
done <<< "$PROJECTS"
! $FAILED || die "Some trees are missing or have the wrong version. Run this script again"

if $BUILD; then
    step "Building PixelOS"
    # The Android build scripts do not support strict mode
    set +euo pipefail
    # shellcheck disable=SC1091
    source build/envsetup.sh
    breakfast nashc && m pixelos || die "The build failed. Look for the first error above"
    step "Done. The zip is in $TOP/out/target/product/nashc/"
else
    step "Everything is ready"
    cat <<EOF
Start the build with:

    cd $TOP
    source build/envsetup.sh
    breakfast nashc
    m pixelos

The zip will be in out/target/product/nashc/
EOF
fi
