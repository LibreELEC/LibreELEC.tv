# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2016-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="hddtemp"
PKG_VERSION="0.4.5"
PKG_SHA256="cfb715a8b264baa4afc3754c0f8a0bcf39165d31818501fcf2f32cfb55931ee3"
PKG_LICENSE="GPL-2.0-or-later"
PKG_SITE="https://savannah.nongnu.org/projects/hddtemp"
PKG_URL="https://github.com/vitlav/hddtemp/archive/v${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain"
PKG_LONGDESC="A utility that gives you the temperature of your hard drive by reading S.M.A.R.T.."
PKG_BUILD_FLAGS="-sysroot -cfg-libs"
PKG_TOOLCHAIN="autotools"

PKG_CONFIGURE_OPTS_TARGET="--with-db-path=/storage/.kodi/addons/virtual.system-tools/data/hddtemp.db"

post_makeinstall_target() {
  mkdir -p ${INSTALL}/usr/share/misc
  cp ${PKG_DIR}/db/* ${INSTALL}/usr/share/misc
}
