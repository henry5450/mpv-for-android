# mpv-for-android

为 Android arm64 构建的 **mpv CLI 独立 ELF**。依赖全部静态链接，配置/缓存路径已编译进
二进制：**不需要启动脚本，也不需要 export 任何环境变量**，可以单独放进
KernelSU / Magisk 模块。

- mpv：`v0.42.0-232-g1eab28e7b`（`1eab28e7b5adab874dbe3dc5bb3883ec34be3d94`）
- FFmpeg：`n9.1`、libplacebo `7.402.0`、libass `0.17.5`
- Lua 5.2.4、curl 8.23.0（mbedTLS 3.6.8）、dav1d、fontconfig 2.18.4、freetype 2.15.0
- 系统要求：**Android 10（API 29）+，arm64**
- 动态依赖仅有 bionic 系统库：`libc`、`libm`、`libdl`、`libandroid`、
  `libmediandk`、`libOpenSLES`、`libEGL`

## 下载

在 [Releases](https://github.com/henry5450/mpv-for-android/releases) 下载 `mpv`
与 `SHA256SUMS`。

## 直接使用

```sh
adb push mpv /data/local/tmp/mpv
adb shell chmod 755 /data/local/tmp/mpv
adb shell /data/local/tmp/mpv /sdcard/Music/FTL.mp3
adb shell /data/local/tmp/mpv --vo=tct /sdcard/Movies/xxx.mkv
```

### 配置（首次，一次即可）

```sh
adb shell mkdir -p /data/local/tmp/home/usr/etc/fonts \
                    /data/local/tmp/home/usr/etc/mpv \
                    /data/local/tmp/home/tmp \
                    /data/local/tmp/home/usr/var/state
adb push config/fonts.conf /data/local/tmp/home/usr/etc/fonts/
adb push config/mpv.conf   /data/local/tmp/home/usr/etc/mpv/
```

## 内置路径

ELF 启动时会设置以下变量（已显式设置的环境变量优先；`TMPDIR` 仅在未设置或为
adb shell 默认的 `/data/local/tmp` 时重定向）：

| 变量 | 值 |
| --- | --- |
| `HOME`（仅当为空或 `/`） | `/data/local/tmp/home` |
| `MPV_HOME` | `/data/local/tmp/home/usr/etc/mpv` |
| `FONTCONFIG_FILE` | `/data/local/tmp/home/usr/etc/fonts/fonts.conf` |
| `TMPDIR` | `/data/local/tmp/home/tmp` |
| `XDG_CACHE_HOME` | `/data/local/tmp/home/tmp/cache` |
| `XDG_STATE_HOME` | `/data/local/tmp/home/usr/var/state` |

因此静态 ELF 可以放在只读模块里，配置、缓存、状态都在模块外：

```text
/data/local/tmp/home/usr/etc/fonts/fonts.conf   # fontconfig 配置
/data/local/tmp/home/usr/etc/mpv/mpv.conf       # mpv 配置
/data/local/tmp/home/tmp/fontconfig/            # 字体缓存
/data/local/tmp/home/tmp/cache/mpv/             # cache-on-disk
/data/local/tmp/home/usr/var/state/mpv/         # watch-later 状态
```

## 放进 KernelSU/Magisk 模块

模块里只需要放 ELF 这一个静态文件：

```sh
adb push mpv /data/local/tmp/mpv
adb shell su -c 'cp /data/local/tmp/mpv /data/adb/modules/custom_system_shell/system/bin/mpv
  chown system:system /data/adb/modules/custom_system_shell/system/bin/mpv
  chmod 755 /data/adb/modules/custom_system_shell/system/bin/mpv
  chcon u:object_r:system_file:s0 /data/adb/modules/custom_system_shell/system/bin/mpv'
```

`/system/bin` 是启动时构建的 overlay，运行中新增的模块文件不会立刻出现；**重启**后：

```sh
/system/bin/mpv /sdcard/Music/FTL.mp3
```

## 配置说明

`config/mpv.conf`：

```ini
ao=aaudio
audio-display=no
```

- `ao=aaudio`：CLI 没有 JavaVM，audiotrack 不可用；直接选 Android 原生 AAudio。
- `audio-display=no`：音频文件的内嵌封面不再被当成视频轨道，避免初始化 vo 时
  打印 JavaVM 报错（封面仍会列在轨道信息里，显示为 `○`）。

## 功能与限制

- 视频输出：`tct`、`kitty`、`image`、`null`；`gpu`/`gpu-next` 和
  `mediacodec_embed` 需要 Android 窗口，在 CLI 中不可用。
- 音频输出：`aaudio`、`opensles`、`pcm`、`null`。
- 解码：FFmpeg 全部解码器 + dav1d（AV1 软解），GPL/version3。
- 字幕：libass + fontconfig + harfbuzz。
- 终端看视频请用 `--vo=tct`；独立 CLI 没有 JavaVM/Surface，**MediaCodec 硬解不可用**，
  会回退软件解码。

## 构建

见 [buildscripts/README.md](buildscripts/README.md)。源码补丁在 `patches/`：

- `0001-mediacodec-embed-graceful-failure.patch`：无 `--wid` 时不再 assert 崩溃。
- `0002-android-cli-default-paths.patch`：写入上表的默认路径。

## 上游与许可

本项目以 **GPL-2.0-or-later** 发布（见 [LICENSE](LICENSE)），与 mpv 保持一致。
二进制包含 GPL 组件（FFmpeg 以 `--enable-gpl --enable-version3` 构建等）。
完整对应源码 = 本仓库 + `buildscripts` 中固定版本的上游源码 + `patches/`。

上游项目：mpv、FFmpeg、libplacebo、libass、FreeType、fontconfig、FriBidi、
HarfBuzz、libunibreak、libxml2、Lua、curl、mbedTLS、dav1d、zlib。
构建脚本改编自 [mpv-android](https://github.com/mpv-android/mpv-android)（GPL-2.0）。
