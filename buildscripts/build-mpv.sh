#!/bin/bash -e
# Build the mpv CLI for Android arm64 and strip it into ../dist/mpv
#
# Prerequisites:
#   - dependencies built into ./prefix/arm64 (see buildscripts/README.md)
#   - mpv source in ./deps/mpv (or set MPV_SRC)
#
cd "$(dirname "$0")"
BUILDROOT=$PWD
ROOT=$(cd .. && pwd)
PREFIX=$BUILDROOT/prefix/arm64
NDK=${ANDROID_NDK_ROOT:-}
if [ -z "$NDK" ]; then
	echo "Please set ANDROID_NDK_ROOT to your Android NDK path" >&2
	exit 1
fi
MPV_SRC=${MPV_SRC:-$BUILDROOT/deps/mpv}

if [ ! -d "$PREFIX/lib/pkgconfig" ]; then
	echo "Dependency prefix not found: $PREFIX" >&2
	echo "Run ./buildall.sh --arch arm64 --only-deps mpv first." >&2
	exit 1
fi
if [ ! -d "$MPV_SRC" ]; then
	echo "mpv source not found: $MPV_SRC (set MPV_SRC)" >&2
	exit 1
fi
if [ ! -x "$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip" ]; then
	echo "Android NDK not found at $NDK (set ANDROID_NDK_ROOT)" >&2
	exit 1
fi

export ANDROID_NDK_ROOT="$NDK"
export PATH="$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin:$PATH"
unset CC CXX CFLAGS CXXFLAGS CPPFLAGS LDFLAGS
export PKG_CONFIG_SYSROOT_DIR="$PREFIX"
export PKG_CONFIG_LIBDIR="$PREFIX/lib/pkgconfig"

# Apply the source patches (skip ones already applied).
for p in "$ROOT"/patches/*.patch; do
	if git -C "$MPV_SRC" apply --check "$p" >/dev/null 2>&1; then
		git -C "$MPV_SRC" apply "$p"
		echo "applied $(basename "$p")"
	fi
done

BUILD=$BUILDROOT/mpv-build
rm -rf "$BUILD"

meson setup "$BUILD" "$MPV_SRC" \
	--cross-file "$PREFIX/crossfile.txt" \
	--buildtype=release --default-library=static \
	-Dcplayer=true -Dlibmpv=false \
	-Diconv=disabled -Dlua=enabled -Dlibcurl=enabled \
	-Dmanpage-build=disabled -Dbuild-date=false -Dtests=false \
	-Djavascript=disabled -Dzimg=disabled -Dlibarchive=disabled \
	-Duchardet=disabled -Dcdda=disabled -Ddvda=disabled -Ddvdnav=disabled \
	-Dlibbluray=disabled -Dvapoursynth=disabled -Drubberband=disabled \
	-Djpeg=disabled -Dlcms2=disabled -Dcplugins=disabled

ninja -C "$BUILD" -j"${cores:-16}"

mkdir -p "$ROOT/dist"
llvm-strip --strip-all "$BUILD/mpv" -o "$ROOT/dist/mpv"
chmod 755 "$ROOT/dist/mpv"
sha256sum "$ROOT/dist/mpv"
