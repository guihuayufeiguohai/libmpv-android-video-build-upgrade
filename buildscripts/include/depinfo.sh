#!/bin/bash -e

## Dependency versions
#
# Aligned with guihuayufeiguohai/libmpv-darwin-build-upgrade
# (branch vulkan-ios-mpv042, 54e705f) so Android and Apple builds share the
# same media stack:
#   mpv 0.42.0, FFmpeg 8.1.3, libplacebo 7.387.0 + glslang 16.6.0,
#   Vulkan-Headers 1.4.363.0, libbluray 1.5.1 + libudfread 1.2.0,
#   libass 0.17.5, harfbuzz 14.6.0, fribidi 1.0.17, freetype 2.14.3,
#   dav1d 1.5.4, mbedtls 3.6.7, libxml2 2.15.4, uchardet 0.0.8.
#
# NDK r27 is the preinstalled default on GitHub's ubuntu-22.04 runner and
# provides the API 24+ Vulkan/MediaCodec/AAudio headers + stub libraries.

v_sdk=9123335_latest
v_ndk=27.3.13750724
v_sdk_build_tools=36.0.0

v_libass=0.17.5
v_harfbuzz=14.6.0
v_fribidi=1.0.17
v_freetype=2.14.3
v_mbedtls=3.6.7
v_dav1d=1.5.4
v_libxml2=2.15.4
v_ffmpeg=8.1.3
v_mpv=v0.42.0
v_libogg=1.3.5
v_libvorbis=1.3.7
v_libvpx=1.13.0
v_libbluray=1.5.1
v_libudfread=1.2.0
v_libplacebo=7.387.0
v_glslang=16.6.0
v_vulkan_headers=1.4.363.0
v_fast_float=8.3.2
v_glad=2.0.4
v_jinja=3.1.2
v_markupsafe=2.1.2
v_uchardet=0.0.8


## Dependency tree
# I would've used a dict but putting arrays in a dict is not a thing

dep_mbedtls=()
dep_dav1d=()
dep_libxml2=()
dep_libogg=()
dep_libvorbis=(libogg)
dep_libudfread=()
dep_libbluray=(libudfread)
dep_glslang=()
dep_vulkan_headers=()
dep_fast_float=()
dep_glad=()
dep_jinja=()
dep_markupsafe=()
# libplacebo's 3rdparty submodules are replaced from these source trees by
# scripts/libplacebo.sh (fast_float/glad/jinja/markupsafe/Vulkan-Headers).
dep_libplacebo=(glslang vulkan_headers fast_float glad jinja markupsafe)
dep_uchardet=()
dep_freetype2=()
dep_fribidi=()
dep_harfbuzz=()
dep_libass=(freetype fribidi harfbuzz)
if [ -n "${ENCODERS_GPL+x}" ]; then
	dep_ffmpeg=(mbedtls dav1d libxml2 vulkan_headers libvorbis libvpx libx264)
else
	dep_ffmpeg=(mbedtls dav1d libxml2 vulkan_headers)
fi
dep_mpv=(ffmpeg libass libplacebo libbluray uchardet)
