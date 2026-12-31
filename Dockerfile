# syntax=docker/dockerfile:1

# renovate: datasource=docker depName=alpine versioning=docker
ARG ALPINE_VERSION=3.25
# renovate: datasource=docker depName=debian versioning=debian
ARG DEBIAN_VERSION=trixie
# renovate: datasource=docker depName=tonistiigi/xx versioning=docker
ARG XX_VERSION=1.10.0
# renovate: datasource=docker depName=crazymax/osxcross versioning=docker
ARG OSXCROSS_VERSION=26.5-r1

# renovate: datasource=custom.homebrew depName=bzip2
ARG BZIP2_VERSION=1.0.8
ARG BZIP2_SHA256=ab5a03176ee106d3f0fa90e381da478ddae405918153cca248e682cd0c4a2269
# renovate: datasource=custom.release-archive depName=tukaani-project/xz
ARG XZ_VERSION=5.8.5
ARG XZ_SHA256=753b33d20371fc0765e202763ef7771000b255fcb0b73951cf8c2baa86be47d2
# renovate: datasource=custom.release-archive depName=madler/zlib
ARG ZLIB_VERSION=1.3.2
ARG ZLIB_SHA256=d7a0654783a4da529d1bb793b7ad9c3318020af77667bcae35f95d0e42a792f3
# renovate: datasource=custom.release-archive depName=boostorg/boost
ARG BOOST_VERSION=1.89.0
ARG BOOST_SHA256=67acec02d0d118b5de9eb441f5fb707b3a1cdd884be00ca24b9a73c995511f74
# renovate: datasource=custom.homebrew depName=libiconv
ARG LIBICONV_VERSION=1.19.1
ARG LIBICONV_SHA256=9a06844846d664d7122161700c10a64480d7c7bcead3091925a785b38c91edab
# renovate: datasource=custom.llvm-mingw depName=mstorsjo/llvm-mingw
ARG LLVM_MINGW_VERSION=20261215
ARG LLVM_MINGW_AMD64_SHA256=7f4e94c4c3a22644d55d161c15c3c0cb4aae2373a83af87e460bb8c0af7058be
ARG LLVM_MINGW_ARM64_SHA256=8285046ceb5fb848bcdb8db2bdaef075725453b128ab339f8d4498140dd62eb5

FROM --platform=$BUILDPLATFORM tonistiigi/xx:${XX_VERSION} AS xx

FROM crazymax/osxcross:${OSXCROSS_VERSION}-alpine AS osxcross

FROM --platform=$BUILDPLATFORM debian:${DEBIAN_VERSION}-slim AS base
COPY --from=xx / /
RUN apt-get update && apt-get install -y --no-install-recommends \
  ca-certificates clang cmake file git lld llvm make ninja-build pkg-config python3 xz-utils

FROM --platform=$BUILDPLATFORM alpine:${ALPINE_VERSION} AS toolchain-linux
COPY --from=xx / /
RUN apk add --no-cache clang cmake file git lld llvm make ninja pkgconf python3 xz
ARG TARGETPLATFORM
RUN xx-apk add --no-cache xx-c-essentials xx-cxx-essentials linux-headers
ENV CC=xx-clang CXX=xx-clang++ LDFLAGS=-static
ARG LIBICONV_VERSION
ARG LIBICONV_SHA256
ADD --checksum=sha256:${LIBICONV_SHA256} https://ftp.gnu.org/gnu/libiconv/libiconv-${LIBICONV_VERSION}.tar.gz /libiconv.tar.gz
RUN <<'EOT'
  set -eu
  echo 'set(CMAKE_SYSTEM_NAME Linux)' > /toolchain.cmake
  mkdir -p /src/libiconv
  tar -xf /libiconv.tar.gz --strip-components=1 -C /src/libiconv
  cd /src/libiconv
  ./configure --build="$(TARGETPLATFORM= xx-info triple)" --host="$(xx-info triple)" --prefix=/deps --disable-shared --enable-extra-encodings --disable-nls
  make -j3
  make install
EOT

FROM base AS toolchain-darwin
COPY --from=osxcross /osxsdk /xx-sdk
ENV CC=xx-clang CXX=xx-clang++ MACOSX_VERSION_MIN=11.0
ARG TARGETPLATFORM
RUN <<'EOT'
  echo "set(CMAKE_SYSTEM_NAME Darwin)
  set(CMAKE_INSTALL_NAME_TOOL /usr/bin/llvm-install-name-tool)
  set(CMAKE_AR /usr/bin/llvm-ar)
  set(CMAKE_RANLIB /usr/bin/llvm-ranlib)
  set(CMAKE_OSX_SYSROOT $(xx-info sysroot))" > /toolchain.cmake
EOT

FROM base AS mingw-amd64
ARG LLVM_MINGW_VERSION
ARG LLVM_MINGW_AMD64_SHA256
ADD --checksum=sha256:${LLVM_MINGW_AMD64_SHA256} https://github.com/mstorsjo/llvm-mingw/releases/download/${LLVM_MINGW_VERSION}/llvm-mingw-${LLVM_MINGW_VERSION}-ucrt-ubuntu-22.04-x86_64.tar.xz /mingw.tar.xz

FROM base AS mingw-arm64
ARG LLVM_MINGW_VERSION
ARG LLVM_MINGW_ARM64_SHA256
ADD --checksum=sha256:${LLVM_MINGW_ARM64_SHA256} https://github.com/mstorsjo/llvm-mingw/releases/download/${LLVM_MINGW_VERSION}/llvm-mingw-${LLVM_MINGW_VERSION}-ucrt-ubuntu-22.04-aarch64.tar.xz /mingw.tar.xz

FROM mingw-${BUILDARCH} AS toolchain-windows
RUN mkdir /mingw && tar -xf /mingw.tar.xz --strip-components=1 -C /mingw
ENV PATH="/mingw/bin:$PATH"
ARG TARGETPLATFORM
ENV LDFLAGS="-Wl,--no-insert-timestamp"
RUN <<'EOT'
  triple=$(xx-info triple)
  echo "set(CMAKE_SYSTEM_NAME Windows)
  set(CMAKE_C_COMPILER $triple-clang)
  set(CMAKE_CXX_COMPILER $triple-clang++)
  set(CMAKE_RC_COMPILER $triple-windres)" > /toolchain.cmake
EOT

FROM toolchain-${TARGETOS} AS deps
ENV CMAKE_TOOLCHAIN_FILE=/toolchain.cmake CMAKE_GENERATOR=Ninja CMAKE_BUILD_PARALLEL_LEVEL=3
ENV CMAKE_PREFIX_PATH=/deps
ARG BZIP2_VERSION
ARG BZIP2_SHA256
ARG XZ_VERSION
ARG XZ_SHA256
ARG ZLIB_VERSION
ARG ZLIB_SHA256
ARG BOOST_VERSION
ARG BOOST_SHA256
ADD --checksum=sha256:${BZIP2_SHA256} https://sourceware.org/pub/bzip2/bzip2-${BZIP2_VERSION}.tar.gz /bzip2.tar.gz
ADD --checksum=sha256:${XZ_SHA256} https://github.com/tukaani-project/xz/releases/download/v${XZ_VERSION}/xz-${XZ_VERSION}.tar.xz /xz.tar.xz
ADD --checksum=sha256:${ZLIB_SHA256} https://github.com/madler/zlib/releases/download/v${ZLIB_VERSION}/zlib-${ZLIB_VERSION}.tar.xz /zlib.tar.xz
ADD --checksum=sha256:${BOOST_SHA256} https://github.com/boostorg/boost/releases/download/boost-${BOOST_VERSION}/boost-${BOOST_VERSION}-cmake.tar.xz /boost.tar.xz
RUN <<'EOT'
  set -eu
  build() {
    lib="$1"
    shift
    mkdir -p /src/$lib
    tar -xf /$lib.tar.xz --strip-components=1 -C /src/$lib
    cmake -S /src/$lib -B /build/$lib -DCMAKE_INSTALL_PREFIX=/deps -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF "$@"
    cmake --build /build/$lib
    cmake --install /build/$lib > /dev/null
  }
  build zlib -DZLIB_BUILD_SHARED=OFF -DZLIB_BUILD_TESTING=OFF
  if [ "$(xx-info os)" = windows ]; then
    CC="$(xx-info triple)-clang"
    mv /deps/lib/libzs.a /deps/lib/libz.a
  fi
  mkdir /src/bzip2
  tar -xf /bzip2.tar.gz --strip-components=1 -C /src/bzip2
  make -C /src/bzip2 -j3 CC="$CC" AR=llvm-ar RANLIB=llvm-ranlib libbz2.a
  cp /src/bzip2/libbz2.a /deps/lib/
  cp /src/bzip2/bzlib.h /deps/include/
  build xz -DBUILD_TESTING=OFF -DXZ_DOC=OFF -DXZ_NLS=OFF -DXZ_TOOL_XZ=OFF -DXZ_TOOL_XZDEC=OFF -DXZ_TOOL_LZMADEC=OFF -DXZ_TOOL_LZMAINFO=OFF
  build boost -DBUILD_TESTING=OFF '-DBOOST_INCLUDE_LIBRARIES=algorithm;container;date_time;filesystem;foreach;format;integer;iostreams;lexical_cast;program_options;ptr_container;range;smart_ptr;typeof;unordered;utility' -DBOOST_INSTALL_LAYOUT=system -DBOOST_IOSTREAMS_ENABLE_ZSTD=OFF -DBOOST_IOSTREAMS_ENABLE_ZLIB=ON -DBOOST_IOSTREAMS_ENABLE_BZIP2=ON
EOT

FROM deps AS build
WORKDIR /src
ARG BUILDKIT_SBOM_SCAN_STAGE=true
ARG GIT_FETCH_HISTORY=0
RUN --mount=target=.,rw <<'EOT'
  set -eu
  if [ "$GIT_FETCH_HISTORY" = 1 ]; then
    if [ "$(git rev-parse --is-shallow-repository)" = true ]; then
      git fetch --unshallow --tags origin
    else
      git fetch --tags origin
    fi
  fi
  os=$(xx-info os)
  ext=""
  # The macOS SDK provides iconv as a system library.
  if [ "$os" = darwin ]; then
    set -- -Diconv_LIBRARY=iconv
  elif [ "$os" = windows ]; then
    ext=.exe
  fi
  cmake -B /build/app -Werror=author -Werror=deprecated -DCONTINUOUS_INTEGRATION=ON -DRUN_TESTS=OFF -DUSE_STATIC_LIBS=ON -DCMAKE_POLICY_DEFAULT_CMP0167=OLD -DBoost_NO_BOOST_CMAKE=ON "$@"
  cmake --build /build/app
  if ! xx-info is-cross; then
    cmake --build /build/app --target style
  fi
  cmake --install /build/app --prefix /install
  suffix="$os-$(xx-info arch)"
  mkdir /out
  cp /install/bin/innoextract$ext /out/innoextract-$suffix$ext
  cp /build/app/unittest$ext /out/unittest-$suffix$ext
  xx-verify --static /out/*
  file /out/*
EOT

FROM scratch AS artifact
COPY --link --from=build /out /
