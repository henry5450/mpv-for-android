#!/bin/bash
# Cross-compile environment matching mpv-android buildscripts (arm64, API 29)
cd "$(dirname "${BASH_SOURCE[0]}")"
: "${ANDROID_NDK_ROOT:?Please set ANDROID_NDK_ROOT to your Android NDK path}"
export ANDROID_NDK_ROOT
export TOOLCHAIN=$ANDROID_NDK_ROOT/toolchains/llvm/prebuilt/linux-x86_64
export PATH="$TOOLCHAIN/bin:$PATH"
unset CC CXX CPATH LIBRARY_PATH C_INCLUDE_PATH CPLUS_INCLUDE_PATH
unset CFLAGS CXXFLAGS CPPFLAGS LDFLAGS
unset PKG_CONFIG_PATH

export ndk_triple=aarch64-linux-android
export ndk_suffix=_arm64
export prefix_dir="$PWD/prefix/arm64"
export CC=$ndk_triple"29-clang"
export CXX=$ndk_triple"29-clang++"
export LDFLAGS="-Wl,-O1,--icf=safe -Wl,-z,max-page-size=16384"
export AR=llvm-ar
export RANLIB=llvm-ranlib
export PKG_CONFIG_SYSROOT_DIR="$prefix_dir"
export PKG_CONFIG_LIBDIR="$prefix_dir/lib/pkgconfig"
export cores=${cores:-16}
