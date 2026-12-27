#!/bin/bash
# =======================================
# Builds the rockchip-mpp library (64-bit AND 32-bit) for SystemR36
# Run this ON the R36 itself: ./build.sh
#
# The folder can be anywhere, also on the SD-card. The building itself is done in /tmp, because the SD-card is
# exFAT and that one can't have the links the build makes (and it's a LOT faster too)
# =======================================
SourceDir="$(dirname "$(readlink -f "$0")")"
OutputDir="$(dirname "$SourceDir")/Install/systemr36/drivers"
Library="librockchip_mpp.so.1"

if [ "$(uname -m)" != "aarch64" ]; then
    echo "Error: this has to be build ON the R36 itself (this is a $(uname -m) system)."
    exit 1
fi

# Do we have everything we need?
Missing=""
for Tool in cmake make gcc g++ patch arm-linux-gnueabihf-gcc; do
    if ! command -v "$Tool" >/dev/null 2>&1; then Missing="$Missing $Tool"; fi
done
if [ -n "$Missing" ]; then
    echo "Error: missing:$Missing"
    echo "These are included in SystemR36. Did you remove them? Then you can get them back with:"
    echo "sudo apt install cmake make gcc g++ patch gcc-arm-linux-gnueabihf"
    exit 1
fi

cd "$SourceDir" || exit 1

# Our changes, only when they are not in there yet (a fresh download of the original source for example)
if patch -p1 -R -s -f --dry-run < changes.patch >/dev/null 2>&1; then
    echo "changes.patch is already applied"
elif patch -p1 -N -s -f --dry-run < changes.patch >/dev/null 2>&1; then
    patch -p1 -N -s -f < changes.patch || exit 1
    echo "changes.patch has been applied"
else
    echo "Error: changes.patch does not fit on this version of the source."
    echo "Do NOT build it without the patch: the original can crash the kernel of the R36!"
    exit 1
fi

BuildDir="$(mktemp -d /tmp/rockchip-mpp.XXXXXX)" || exit 1
trap 'rm -rf "$BuildDir"' EXIT

# Build <arm64|armhf> <strip program> <extra options for cmake>
Build() {
    local Arch="$1"
    local Strip="$2"
    local Log="$BuildDir/$Arch.log"
    shift 2

    echo "Building $Arch, this takes a few minutes..."
    # no-undefined: if something is missing in the library it has to go wrong here, and not on the R36 of the user
    if ! cmake -S . -B "$BuildDir/$Arch" -DCMAKE_BUILD_TYPE=Release -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DBUILD_TEST=OFF \
         -DCMAKE_SHARED_LINKER_FLAGS="-Wl,--no-undefined" "$@" > "$Log" 2>&1 ||
       ! make -C "$BuildDir/$Arch" -j4 rockchip_mpp >> "$Log" 2>&1 ||
       ! "$Strip" --strip-unneeded -o "$BuildDir/$Arch-$Library" "$BuildDir/$Arch/mpp/librockchip_mpp.so.0"; then
        cp "$Log" "$SourceDir/build-$Arch.log"
        tail -n 20 "$Log"
        echo "Error: building $Arch failed, see build-$Arch.log"
        exit 1
    fi

    # Last check: renderD128 may NEVER be used on the R36
    if grep -q "renderD128" "$BuildDir/$Arch-$Library"; then
        echo "Error: the $Arch version still uses renderD128, so the patch is not in there!"
        exit 1
    fi
}

Build arm64 strip
# The library itself is plain C, but cmake insists on also having a C++ compiler. So we just give it the C one, but that
# one doesn't add the maths library (-lm) by itself like the real one does
Build armhf arm-linux-gnueabihf-strip -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=arm \
    -DCMAKE_C_COMPILER=arm-linux-gnueabihf-gcc -DCMAKE_CXX_COMPILER=arm-linux-gnueabihf-gcc -DCMAKE_CXX_COMPILER_WORKS=1 \
    -DCMAKE_CXX_STANDARD_LIBRARIES="-lm" -DCMAKE_C_STANDARD_LIBRARIES="-lm"

# Only when BOTH are good they replace the ones in the Install directory
for Arch in arm64 armhf; do
    install -D -m 755 "$BuildDir/$Arch-$Library" "$OutputDir/$Arch/$Library" || exit 1
done

echo
echo "Done! The new files are in the Install directory:"
ls -la "$OutputDir"/*/"$Library"
echo "See HowToInstall.txt over there to install them"
