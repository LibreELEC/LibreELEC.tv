# RK3328

This is a SoC device for RK3328

**Build**

* `PROJECT=Rockchip DEVICE=RK3328 ARCH=aarch64 UBOOT_SYSTEM=a1 make image`
* `PROJECT=Rockchip DEVICE=RK3328 ARCH=aarch64 UBOOT_SYSTEM=box make image`
* `PROJECT=Rockchip DEVICE=RK3328 ARCH=aarch64 UBOOT_SYSTEM=roc-cc make image`
* `PROJECT=Rockchip DEVICE=RK3328 ARCH=aarch64 UBOOT_SYSTEM=rock64 make image`

**Generic TV box**

`UBOOT_SYSTEM=box` builds a generic RK3318/RK3328 TV box image. It uses the
mainline `rk3328.dtsi`, PWM-controlled `vdd_arm`/`vdd_logic` (no PMIC) and the
internal 100M Ethernet PHY. WiFi, IR, LED and Ethernet reset GPIOs are
best-effort defaults; adjust `rk3328-box.dts` for your board.

**Device tree overlays**

Overlays are built as `*.dtbo` and installed in `/flash/overlays`; U-Boot
applies them at boot through the extlinux `fdtoverlays` keyword. Select
them at build time:

* `PROJECT=Rockchip DEVICE=RK3328 ARCH=aarch64 UBOOT_SYSTEM=box OVERLAYS="rk3328-box-sdio-ext" make image`

or add/remove the line on an existing installation (`/flash` is read-only
until remounted):

* `mount -o remount,rw /flash`
* `sed -i '/^  FDT /a\  FDTOVERLAYS /overlays/rk3328-box-sdio-ext.dtbo' /flash/extlinux/extlinux.conf`
* `mount -o remount,ro /flash`

Available overlays:

| Overlay | Effect |
|---|---|
| `rk3328-box-sdio-ext` | disable `sdio` + `sdmmc_ext`, use `mmc@ff5f0000` (sdmmc_ext pins) as the SDIO/WiFi host |

The base DTB boots with `sdmmc_ext` as the SD card slot and `sdio` as the
SDIO/WiFi host, which is the common RK3318 box layout.

**WiFi (SSV6051)**

The SSV6051 SDIO driver is built as a module (`CONFIG_SSV6051=m`) and its
firmware is shipped by the `ssv6051-firmware` package, which installs
`ssv6051-sw.bin` and `ssv6051-wifi.cfg` into `/lib/firmware`. The driver
attaches to whichever SDIO controller the chip is wired to: `mmc@ff510000`
in the base DTB, or `mmc@ff5f0000` when the `rk3328-box-sdio-ext` overlay
is enabled.

**How to use on an Android device**
- Flash image to a sd-card
- Insert sd-card into the device
- Plug in power and LibreELEC should boot instead of Android
- Remove sd-card from device to boot into Android
