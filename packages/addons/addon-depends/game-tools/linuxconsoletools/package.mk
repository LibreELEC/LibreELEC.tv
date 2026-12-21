# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2016-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="linuxconsoletools"
PKG_VERSION="1.9.0"
PKG_SHA256="805fa9ed6e588fcf2b08e88a4583a7786f3df2255837a7d78e9468cf1fd81885"
PKG_LICENSE="GPL-2.0-or-later"
PKG_SITE="http://sourceforge.net/projects/linuxconsole/"
PKG_URL="https://downloads.sourceforge.net/project/linuxconsole/${PKG_NAME}-${PKG_VERSION}.tar.bz2"
PKG_DEPENDS_TARGET="toolchain"
PKG_LONGDESC="Set of utilities for joysticks and serial devices."
PKG_BUILD_FLAGS="-sysroot"

PKG_MAKE_OPTS_TARGET="SYSTEMD_SUPPORT=0"

makeinstall_target() {
  make install PREFIX="/usr" DESTDIR="${INSTALL}"
}
