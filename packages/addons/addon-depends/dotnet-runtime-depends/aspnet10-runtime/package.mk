# SPDX-License-Identifier: GPL-2.0-only
# Copyright (C) 2022-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="aspnet10-runtime"
PKG_VERSION="10.0.16"
PKG_LICENSE="MIT"
PKG_SITE="https://dotnet.microsoft.com/"
PKG_DEPENDS_TARGET="toolchain"
PKG_LONGDESC="ASP.NET Core Runtime enables you to run existing web/server applications."
PKG_TOOLCHAIN="manual"

case "${ARCH}" in
  "aarch64")
    PKG_SHA256="b858b1e2d93e998f25f8e768a46a1ee45b984f5ccd7f95ec101f49daa193d89c"
    PKG_URL="https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-linux-arm64.tar.gz"
    ;;
  "arm")
    PKG_SHA256="9b2355b34982603c446919cb4b76d7c0d67f9076a4353c87e07b22ded19081f3"
    PKG_URL="https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-linux-arm.tar.gz"
    ;;
  "x86_64")
    PKG_SHA256="bb225aa1cf980003c5f6127cfd3311095464a02d387d3f6fea40660cc83577fb"
    PKG_URL="https://builds.dotnet.microsoft.com/dotnet/aspnetcore/Runtime/10.0.16/aspnetcore-runtime-10.0.16-linux-x64.tar.gz"
    ;;
esac
PKG_SOURCE_NAME="aspnetcore-runtime_${PKG_VERSION}_${ARCH}.tar.gz"
