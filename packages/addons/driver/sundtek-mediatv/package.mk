# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2009-2016 Stephan Raue (stephan@openelec.tv)
# Copyright (C) 2019-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="sundtek-mediatv"
PKG_VERSION="261204.081513"
PKG_REV="0"
PKG_ARCH="any"
PKG_LICENSE="LicenseRef-nonfree"
PKG_SITE="https://support.sundtek.com/"
PKG_DEPENDS_TARGET="xmlstarlet:host 7-zip:host"
PKG_SECTION="driver/dvb"
PKG_SHORTDESC="Sundtek MediaTV: a Linux driver to add support for SUNDTEK USB DVB devices"
PKG_LONGDESC="Install this to add support for Sundtek USB DVB devices."
PKG_TOOLCHAIN="manual"

PKG_IS_ADDON="yes"
PKG_ADDON_NAME="Sundtek MediaTV"
PKG_ADDON_TYPE="xbmc.service"

case "${ARCH}" in
  "aarch64")
    PKG_SHA256="0f1dea21b5ecf64f25b80270d272874ed70669e66df25dcdb332dfb5f65aa506"
    PKG_URL="https://sundtek.de/media/netinst/arm64/installer.tar.gz"
    ;;
  "arm")
    PKG_SHA256="7f9fe5d15ae5c9ab94d0494fa1a03f367632f1bdab5f7a319845490b48a1d966"
    PKG_URL="https://sundtek.de/media/netinst/armsysvhf/installer.tar.gz"
    ;;
  "x86_64")
    PKG_SHA256="e4a3e3ba68642e8ef2574b806e8e90fb28e71258a634168bd4d54a39c2782d19"
    PKG_URL="https://sundtek.de/media/netinst/64bit/installer.tar.gz"
    ;;
esac

PKG_SOURCE_NAME="sundtek-mediatv-${ARCH}-${PKG_VERSION}.tar.gz"

unpack() {
  mkdir -p ${PKG_BUILD}
    tar -xzf ${SOURCES}/${PKG_NAME}/${PKG_SOURCE_NAME} -C ${PKG_BUILD}
}

make_target() {
  chmod -R 755 opt/ etc/

  safe_remove opt/bin/getinput.sh
  safe_remove opt/bin/lirc.sh
  safe_remove opt/lib/pm/

  echo "sundtek_installer_${PKG_VERSION}.sh" >version.used
}

addon() {
  mkdir -p ${ADDON_BUILD}/${PKG_ADDON_ID}/config/
  cp -P ${PKG_DIR}/config/* ${ADDON_BUILD}/${PKG_ADDON_ID}/config/
  cp -P ${PKG_DIR}/settings-default.xml ${ADDON_BUILD}/${PKG_ADDON_ID}/
  cp -Pa ${PKG_BUILD}/opt/bin ${ADDON_BUILD}/${PKG_ADDON_ID}/
  cp -Pa ${PKG_BUILD}/opt/lib ${ADDON_BUILD}/${PKG_ADDON_ID}/
  cp ${PKG_BUILD}/version.used ${ADDON_BUILD}/${PKG_ADDON_ID}/
}
