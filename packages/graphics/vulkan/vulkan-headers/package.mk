# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2018-present Frank Hartung (supervisedthinking (@) gmail.com)
# Copyright (C) 2021-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="vulkan-headers"
PKG_VERSION="1.4.372"
PKG_SHA256="836b7b577972bbc7b263a0f42471dae3763f73b1c9936c07995abf53daaaa182"
PKG_LICENSE="Apache-2.0 OR MIT"
PKG_SITE="https://github.com/KhronosGroup/Vulkan-Headers"
PKG_URL="https://github.com/KhronosGroup/Vulkan-Headers/archive/v${PKG_VERSION}.tar.gz"
PKG_DEPENDS_HOST="toolchain:host"
PKG_DEPENDS_TARGET="toolchain"
PKG_LONGDESC="Vulkan Header files and API registry"

post_makeinstall_target() {
  safe_remove "${INSTALL}/usr/share"
}
