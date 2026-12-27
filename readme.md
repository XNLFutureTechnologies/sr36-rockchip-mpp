# Rockchip MPP for SystemR36

Hardware H.264/H.265 (HEVC) video decoding for the R36H/R36S (RK3326) on SystemR36.
This is Rockchip MPP 1.1.0, patched for our 4.4 kernel.

**Just want to use it?** Then install the package `sr36-rockchip-mpp` from within Loft on your R36.
On a normal SystemR36 installation it's already installed.

| Where | What |
|---|---|
| [README.txt](README.txt) | what it is, how to build it, how to remove it |
| [Install](Install) | the ready to use 64-bit and 32-bit libraries, with [HowToInstall.txt](Install/HowToInstall.txt) |
| [source](source) | the source with our changes in it, `build.sh` and `changes.patch` |
| [LICENSE.txt](LICENSE.txt) | the licence of rockchip-mpp (Apache-2.0 or MIT) |

**Only for the 4.4 kernel of SystemR36!** Other kernels have their own driver for the video chip.

Original source: https://github.com/rockchip-linux/mpp
