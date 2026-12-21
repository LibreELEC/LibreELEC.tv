# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2009-2016 Stephan Raue (stephan@openelec.tv)
# Copyright (C) 2018-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="libshairplay"
PKG_VERSION="20b288ec660c1a7df56992769382e19ddb6db924"
PKG_SHA256="f8fbf2fd94479dbd4cdeee3c888c38a7645ea2fca86f93ea1240c8f1234e71c5"
PKG_LICENSE="LGPL-2.1-or-later"
PKG_SITE="https://github.com/juhovh/shairplay"
PKG_URL="https://github.com/juhovh/shairplay/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain avahi"
PKG_LONGDESC="Apple airplay and raop protocol server"
PKG_TOOLCHAIN="autotools"

pre_configure_target() {
  CFLAGS+=" -I${SYSROOT_PREFIX}/usr/include/avahi-compat-libdns_sd"
}
