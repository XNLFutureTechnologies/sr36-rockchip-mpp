#!/bin/bash
# =======================================
# Installs the rockchip-mpp video decoder library on SystemR36
# Usage: sudo ./install.sh
# =======================================
if [ "$(id -u)" -ne 0 ]; then
    echo "Please run this with sudo: sudo ./install.sh"
    exit 1
fi

if [ ! -d /systemr36/bin ]; then
    echo "Error: this only works ON SystemR36 itself."
    exit 1
fi

cd "$(dirname "$(readlink -f "$0")")" || exit 1

# Both versions have to be there before we touch anything
for Arch in arm64 armhf; do
    if [ ! -s "systemr36/drivers/$Arch/librockchip_mpp.so.1" ]; then
        echo "Error: systemr36/drivers/$Arch/librockchip_mpp.so.1 is missing."
        echo "Copy the entire Install directory, or build it first (see README.txt)"
        exit 1
    fi
done

install -d -m 755 -o r36 -g r36 /systemr36/drivers /systemr36/drivers/arm64 /systemr36/drivers/armhf /systemr36/licenses || exit 1
for Arch in arm64 armhf; do
    install -m 755 -o r36 -g r36 "systemr36/drivers/$Arch/librockchip_mpp.so.1" "/systemr36/drivers/$Arch/librockchip_mpp.so.1" || exit 1
done
install -m 644 -o r36 -g r36 systemr36/licenses/rockchip-mpp.txt /systemr36/licenses/rockchip-mpp.txt || exit 1
install -m 644 -o root -g root etc/udev/rules.d/90-r36-videodecoder.rules /etc/udev/rules.d/90-r36-videodecoder.rules || exit 1

# Only the group video may use the video chip, so make sure that it exists and that our user is in it
# (is normally already the case on SystemR36, and then this doesn't change anything)
groupadd -f -r video || exit 1
if ! id -nG r36 | grep -qw video; then
    usermod -aG video r36 || exit 1
    echo "NOTE: The user r36 has been added to the group video, please reboot after the installation!"
fi

# Use the new rule right away, so we don't need a reboot
udevadm control --reload
udevadm trigger --action=add --name-match=vpu_service 2>/dev/null
udevadm trigger --action=add --name-match=hevc_service 2>/dev/null
udevadm settle

echo "The video decoder has been installed:"
ls -la /dev/vpu_service /dev/hevc_service /systemr36/drivers/*/librockchip_mpp.so.1
