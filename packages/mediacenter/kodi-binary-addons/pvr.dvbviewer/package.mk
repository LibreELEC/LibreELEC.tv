# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2009-2016 Stephan Raue (stephan@openelec.tv)
# Copyright (C) 2018-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="pvr.dvbviewer"
PKG_VERSION="22.4.0-Piers"
PKG_SHA256="850dd750052ca46088840bde21eb6fba83a41ac403b2191bb1e5fd8d3c6ceed2"
PKG_REV="1"
PKG_ARCH="any"
PKG_LICENSE="GPL-2.0-or-later"
PKG_SITE="https://github.com/kodi-pvr/pvr.dvbviewer"
PKG_URL="https://github.com/kodi-pvr/pvr.dvbviewer/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain tinyxml ${MEDIACENTER}:host"
PKG_SECTION=""
PKG_SHORTDESC="pvr.dvbviewer"
PKG_LONGDESC="pvr.dvbviewer"

PKG_IS_ADDON="yes"
PKG_ADDON_TYPE="xbmc.pvrclient"
