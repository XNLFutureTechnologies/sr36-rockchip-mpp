===============================================================================================
rockchip-mpp - the video decoder of the RK3326 for SystemR36
===============================================================================================
A library that lets programs decode films with the video chip instead of the processor.
Found out about this module during development of another module I'm working on,
where it turns out to be a HUGE advantage in certain games their intro videos,
cutscenes etc which for example where an absurdly high resolution (compared to
the 640x480 display of the R36 that is), which tanked performance when those videos had to be downscaled to fit on screen.

Where it goes on the device
  /systemr36/drivers/arm64/librockchip_mpp.so.1       64-bit programs
  /systemr36/drivers/armhf/librockchip_mpp.so.1       32-bit programs
  /systemr36/licenses/rockchip-mpp.txt                licence
  /etc/udev/rules.d/90-r36-videodecoder.rules         lets the group video use /dev/vpu_service and /dev/hevc_service

What is what in here
  Install         everything which is needed to install it (manually), including the ready to use files
  source          the source, with our changes already in it
    build.sh      builds the 64-bit and the 32-bit version ON the R36
    changes.patch our changes. The build script applies it by itself if it isn't in the source yet
  LICENSE.txt     the licence of rockchip-mpp


====================
 Manually Building it yourself
====================
  NOTE: For most standard users it is NOT! recommended to build it yourself but to just
        install the package from within Loft on your R36! Those who want to do a manual
        installation can also do so though by running the install script from the Install
        directory.

  You will need to do this ON the R36 itself (with SystemR36 of course). So NOT on your PC, and also not with things like
  a chroot! Everything you need for it (compilers, libraries and headers) is already included in SystemR36, and this way
  we know for sure that it was made with exactly the same libraries as it will be used with.

  Copy this entire directory to the R36. It doesn't matter where, so the SD-card is also just fine.
  Then go into the directory source and run:
    1. chmod +x build.sh
    2. ./build.sh

  It builds both the 64-bit and the 32-bit version, which takes about 11 minutes. The building itself is done
  in /tmp (needs less than 100 MB) and is cleaned up again when it's done. If both versions are good then it puts
  them in the Install directory and you can continue with 'Installing' below. If something goes wrong then the
  files in the Install directory are not touched, and you can find out why in build-arm64.log or build-armhf.log.

  Want to use a newer version of the original source? Then replace the files in the source directory with it, but keep
  build.sh and changes.patch! If the patch doesn't fit anymore then the build script will tell you and stop, because
  without it the library can crash the kernel of the R36.

====================
 Installing
====================
  For installation instructions I would like to refer you to the HowToInstall.txt in the directory
  Install. That directory has the files needed for a manual installation already in it.
  This directory will also automatically contain the files you build manually using the build script!


====================
 Uninstalling (MANUALLY!)
====================
  Remove the four files above and reboot, most applicastions will then fallback to using the processor again:
    sudo rm /systemr36/drivers/arm64/librockchip_mpp.so.1
    sudo rm /systemr36/drivers/armhf/librockchip_mpp.so.1
    sudo rm /systemr36/licenses/rockchip-mpp.txt
    sudo rm /etc/udev/rules.d/90-r36-videodecoder.rules
    sudo reboot

  Did you install it with Loft (or did it come with SystemR36)? Then use this instead:
    sudo dpkg --force-remove-protected -r sr36-rockchip-mpp
    sudo reboot

  Do however note that if you in the meantime have installed, developed/build an application or
  game which does actually need it, that application/game will no longer run after removing it
  if it doesn't have a proper fallback path build in!



====================
 Original Source
====================
  https://github.com/rockchip-linux/mpp, version 1.1.0, commit 9b56348cc61393c84662e6d6dd78feae67773a36
  Licence: Apache-2.0 or MIT, see LICENSE.txt
  Changed: only /dev/dri/card0 is used, never renderD128, that one can crash the kernel (source/changes.patch)


====================
 !!Warning!!
====================
 It's specifically for our 4.4 kernel which has the vpu_service driver!
 A different (for example mainline) kernel will have its own driver for the video chip!

 Seeing "unknown vpu service ioctl cmd 40086c01" in dmesg? That one is harmless: the library first asks it in a way
 which our kernel doesn't know, and then does it the way it does know.
