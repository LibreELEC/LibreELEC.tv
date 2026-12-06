# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present Team LibreELEC (https://libreelec.tv)

# Firmware taken from https://github.com/armbian/firmware
#   ssv6051-sw.bin   (last changed in 4f33a9c67bb8e6d4e7bb6ccb3adf39d56fcf84ab)
#                    sha256 1885f3ea51a62b0773893f0eb86cab406bfec112976e230b9052449f457cb982
#   ssv6051-wifi.cfg (same repository, 'firmware_path = /lib/firmware/')
#                    sha256 577deee45b88f49d447996053628d2033d02100bacf41654c62e83cca98777ec
# Both files are vendored in sources/ because the upstream repository is
# ~270MB and only these two files are needed.

PKG_NAME="ssv6051-firmware"
PKG_VERSION="4f33a9c67bb8e6d4e7bb6ccb3adf39d56fcf84ab"
PKG_LICENSE="Proprietary"
PKG_SITE="https://github.com/armbian/firmware"
PKG_URL=""
PKG_DEPENDS_TARGET="toolchain"
PKG_LONGDESC="Firmware and configuration for the SSV6051 SDIO WiFi chip"
PKG_TOOLCHAIN="manual"

makeinstall_target() {
  mkdir -p ${INSTALL}/$(get_full_firmware_dir)
  cp -v ${PKG_BUILD}/ssv6051-sw.bin ${INSTALL}/$(get_full_firmware_dir)
  cp -v ${PKG_BUILD}/ssv6051-wifi.cfg ${INSTALL}/$(get_full_firmware_dir)
}
