# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2018-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="mpd-mpc"
PKG_VERSION="0.36"
PKG_SHA256="5994b855611f1dcd40f91791a2c3e29214d77e5726bc57625eea4e68aa774c88"
PKG_LICENSE="GPL-2.0-or-later"
PKG_SITE="https://www.musicpd.org"
PKG_URL="https://www.musicpd.org/download/mpc/0/mpc-${PKG_VERSION}.tar.xz"
PKG_DEPENDS_TARGET="toolchain libiconv libmpdclient"
PKG_LONGDESC="Command-line client for MPD."
PKG_BUILD_FLAGS="-sysroot"
