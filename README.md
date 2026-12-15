# libmpv-android-video-build-upgrade

Android `libmpv` + FFmpeg + libplacebo build, upgraded to match
[`guihuayufeiguohai/libmpv-darwin-build-upgrade`](https://github.com/guihuayufeiguohai/libmpv-darwin-build-upgrade)
(branch `vulkan-ios-mpv042`, `54e705f`).

The resulting `libmpv.so` keeps the `media_kit` Android ABI (same `mpv_lavc_set_java_vm`
JNI entry point, same `libmediakitandroidhelper.so` helper packaging), so existing
`media_kit` / `media_kit_video` apps can drop it in by updating the jar URLs in
`media_kit_libs_android_video`.

## What changed vs upstream `media-kit/libmpv-android-video-build`

### Versions (aligned with darwin)

| Component | Old | New |
|---|---|---|
| mpv | 0.37-ish (`78d4374`) | **0.42.0** |
| FFmpeg | 6.0 | **8.1.3** |
| libplacebo | — | **7.387.0** (Vulkan + OpenGL ES + DOVI, static) |
| glslang | — | **16.6.0** (static SPIR-V compiler for libplacebo) |
| Vulkan-Headers | — | **1.4.363.0** |
| libbluray / libudfread | — | **1.5.1 / 1.2.0** |
| libass | 0.17.1 | **0.17.5** |
| harfbuzz / fribidi / freetype | 7.2.0 / 1.0.12 / 2.13.0 | **14.6.0 / 1.0.17 / 2.14.3** |
| dav1d | 1.2.0 | **1.5.4** |
| mbedtls / libxml2 | 3.4.0 / 2.10.3 | **3.6.7 / 2.15.4** |
| NDK / API | r25c / 21 | **r27 (27.3.13750724) / 24** |

`uchardet` is not built: mpv's `-Duchardet=enabled` hard-requires `iconv`, and Android's
bionic only provides `iconv_open` from API 28. Keeping API 24 support (Vulkan) wins
over subtitle charset auto-detection.

### mpv patches (same order as darwin, plus Android JNI)

1. `0001-mpv_lavc_set_java_vm.patch` — rebased to mpv 0.42 (`include/mpv/client.h`,
   `player/client.c`); keeps `media_kit`'s MediaCodec JNI bootstrap working.
2. `0010-mpv-042-bluray-http.patch` — HTTP/HTTPS Blu-ray ISO streaming + `.iso`/`.img`
   autodetection (Blu-ray over network).
3. `0020..0023-mpv-042-vulkan-000{1..4}` — `MPV_RENDER_API_TYPE_VULKAN`, hwdec device
   extensions, persistent shader cache, gpu-next Vulkan backend (mpv_kit extensions).
4. `0030-mpv-041-vulkan-0011-mkv-subtitle-preroll.patch` — PGS/VobSub subtitle preroll
   (10 s, every seek).
5. `0031-mpv-041-vulkan-0013-hwdec-error-grace.patch` — bounded grace window after a
   hardware decode error before falling back to software.
6. `0032-mpv-041-vulkan-0015-hwdec-keyframe-seek.patch` — hwdec-change seek uses
   keyframe seek (avoids Blu-ray resume freeze).

`libplacebo-7.387-pq-black.patch` (from darwin) is applied in `scripts/libplacebo.sh`:
forces PQ (HDR10 / Dolby Vision) sources to absolute black so HDR output is not
washed out.

FFmpeg patches from the old Android tree (`dash_base_url_escape`, `hls_mp4_seek`)
are already upstream in FFmpeg 8.1.3, so they were dropped (darwin dropped them for
the same reason). `fftools-ffi` is also dropped: darwin's Vulkan build does not use
it and `media_kit` does not call it.

### FFmpeg configure (all flavours)

* `--enable-vulkan` (FFmpeg Vulkan hwaccel: `hevc_vulkan` / `h264_vulkan` / `av1_vulkan`
  on devices that expose Vulkan Video).
* Android MediaCodec: `--enable-jni --enable-mediacodec` (as before).
* Added missing Blu-ray / HDR audio-video components to the `default` flavour:
  `mlp`, `truehd`, `pgssub`, `vc1`, `vc1image`, `rv10/rv20/rv30/rv40`, `vc1` parser,
  `rv34` parser, `mlp` parser, `mlp` demuxer.
* Removed the obsolete `--disable-postproc` (libpostproc was removed in FFmpeg 8).

### mpv configure

* `-Dvulkan=enabled -Dgl=enabled -Degl-android=enabled` — both
  `gpu-context=android` (OpenGL ES, used with zero-copy `hwdec=mediacodec`)
  and `gpu-context=androidvk` (Vulkan, HDR swapchain / `hwdec=vulkan`).
* `-Dandroid-media-ndk=enabled` — `hwdec=mediacodec` AImageReader zero-copy interop.
* `-Dlibbluray=enabled` — Blu-ray ISO/BDMV playback.
* `-Daaudio=enabled -Dopensles=enabled -Daudiotrack=enabled`.
* Configure-time assertions fail the build if `VULKAN`, `LIBPLACEBO`, `LIBBLURAY`,
  `ANDROID_MEDIA_NDK`, `EGL_ANDROID` or `GL` was silently dropped.

## Build (GitHub Actions)

* Tag pushes (`v*`) build all three flavours (`default`, `full`,
  `encoders-gpl`) in parallel for all four ABIs (`arm64-v8a`, `armeabi-v7a`,
  `x86`, `x86_64`) and publish `default-<abi>.jar`, `full-<abi>.jar`,
  `encoders-gpl-<abi>.jar` and debug-symbol zips to a GitHub Release.
* Manual `workflow_dispatch` accepts `flavor` (`all`/`default`/`full`/`encoders-gpl`)
  and `archs` (e.g. `arm64`) for quick iteration.

## media_kit integration (Android)

`media_kit_libs_android_video` downloads the jars from this repository's releases.
`media_kit_video`'s `AndroidVideoController` now defaults to:

```
vo=gpu-next  gpu-api=opengl  gpu-context=android
hwdec=mediacodec,mediacodec-copy
```

Hardware decoding is preserved on `gpu-next`: mpv's `hwdec_get_tex()` wraps the
`GL_TEXTURE_EXTERNAL_OES` texture produced by the `aimagereader` interop into a
libplacebo texture with `pl_opengl_wrap()`, so the zero-copy MediaCodec path and
libplacebo tone mapping coexist (`vo=gpu` remains available and uses the same
interop directly).

Dolby Vision on Android:

* **Profile 8** has an HDR10-compatible base layer, so MediaCodec decodes it in
  hardware and libplacebo tone maps it as HDR10 (dynamic RPU metadata is not
  available).
* **Profile 5** is IPT-PQ-C2 with no HDR10 fallback, and MediaCodec/FFmpeg never
  transport the DOVI RPU, so hardware-decoded Profile 5 has wrong colors.
  `media_kit_video` detects `current-tracks/video/dolby-vision-profile == 5` and
  sets `hwdec=no` for that title; FFmpeg then emits `AV_FRAME_DATA_DOVI_METADATA`
  and libplacebo applies the full Dolby Vision reshaping + tone mapping.
  (iOS gets Profile 5 in hardware because VideoToolbox decodes Dolby Vision
  itself; Android has no equivalent path in FFmpeg's MediaCodec wrapper.)

Minimum Android version: **7.0 (API 24)** — required by `libvulkan.so`.
