# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2026-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="kmsvnc"
PKG_VERSION="c927a25f70ec295db16a8300cc44b49003f39d9c"
PKG_VERSION_DATE="2026-12-22"
PKG_SHA256="54ba058e875dbf7082e8ea6b52e17bab45b2a214fcbc853e7e58f10da93f0b3b"
PKG_REV="0"
PKG_ARCH="any"
PKG_LICENSE="MIT"
PKG_SITE="https://github.com/Eugeniusz-Gienek/kmsvnc"
PKG_URL="https://github.com/Eugeniusz-Gienek/kmsvnc/archive/${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain cargo:host"
PKG_SECTION="service"
PKG_SHORTDESC="VNC Server (kmsvnc): Kodi's screen in any VNC app"
PKG_LONGDESC="kmsvnc (${PKG_VERSION_DATE}) shows Kodi's screen to VNC apps on the local network, read straight from the graphics card (KMS/DRM), and takes their mouse and keyboard through uinput."
PKG_TOOLCHAIN="manual"

PKG_IS_ADDON="yes"
PKG_ADDON_NAME="VNC Server (kmsvnc)"
PKG_ADDON_ICON_NAME="KMSVNC"
PKG_ADDON_TYPE="xbmc.service"
PKG_MAINTAINER="Eugeniusz-Gienek"

make_target() {
  export RUSTC_LINKER=${CC}
  cargo build \
    --target ${TARGET_NAME} \
    --release

  ${STRIP} ${PKG_BUILD}/.${TARGET_NAME}/target/${TARGET_NAME}/release/kmsvnc
}

addon() {
  mkdir -p ${ADDON_BUILD}/${PKG_ADDON_ID}/bin
    cp ${PKG_BUILD}/.${TARGET_NAME}/target/${TARGET_NAME}/release/kmsvnc \
       ${ADDON_BUILD}/${PKG_ADDON_ID}/bin
}
