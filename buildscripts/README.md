# 构建说明

目标：`aarch64-linux-android`，API 29，依赖全部静态链接，只动态依赖 bionic 系统库。

## 环境要求

- Linux x86_64
- Android NDK r29，设置 `ANDROID_NDK_ROOT`
- `meson >= 1.11`（fontconfig 2.18.4 的要求）
- `ninja`、`gperf`、`wget`、`git`、`bzip2`、`xz`
- 约 5 GB 磁盘；16 核约 20 分钟

```sh
python3 -m pip install --user "meson>=1.11"
```

## 构建

```sh
export ANDROID_NDK_ROOT=/path/to/android-ndk-r29
bash include/download-deps.sh
./buildall.sh --arch arm64 --only-deps mpv
./build-mpv.sh
```

产物：`../dist/mpv`（已 strip）。

## 说明

- `download-deps.sh` 固定了 mpv、FFmpeg（n9.1）、dav1d、libplacebo 的版本；
  libass 使用 0.17.5 官方 release 压缩包（自带 configure，不需要 autotools）。
- 依赖版本见 `include/depinfo.sh`，ffmpeg 使用静态库，arm64 需要
  `--ar=llvm-ar`（已修正）。
- `build-mpv.sh` 会自动应用 `../patches/*.patch`，然后按以下选项构建：
  `cplayer=true`、`libmpv=false`、静态依赖、关闭 iconv/其他不需要的后端。
- 单独重建某个依赖：`./build-rest.sh <name>`（需要 `prefix/arm64` 已生成）。
- `buildall.sh` 会在 `prefix/arm64/` 生成 meson crossfile，`build-mpv.sh` 直接使用。

## 来源

构建脚本改编自 [mpv-android](https://github.com/mpv-android/mpv-android)
的 `buildscripts/`（GPL-2.0），已做 Android CLI 静态构建适配。
