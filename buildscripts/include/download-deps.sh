#!/bin/bash -e

. ./include/depinfo.sh

[ -z "$WGET" ] && WGET=wget

mkdir -p deps && cd deps

fetch () {
	# fetch <url> <output-file>
	[ -f "$2" ] || $WGET -q -O "$2" "$1"
}

# mbedtls
if [ ! -d mbedtls ]; then
	fetch "https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-${v_mbedtls}/mbedtls-${v_mbedtls}.tar.bz2" mbedtls.tar.bz2
	tar -xf mbedtls.tar.bz2 && mv mbedtls-${v_mbedtls} mbedtls && rm mbedtls.tar.bz2
fi

# dav1d
if [ ! -d dav1d ]; then
	fetch "https://downloads.videolan.org/pub/videolan/dav1d/${v_dav1d}/dav1d-${v_dav1d}.tar.xz" dav1d.tar.xz
	tar -xf dav1d.tar.xz && mv dav1d-${v_dav1d} dav1d && rm dav1d.tar.xz
fi

# libxml2
if [ ! -d libxml2 ]; then
	fetch "https://download.gnome.org/sources/libxml2/${v_libxml2%.*}/libxml2-${v_libxml2}.tar.xz" libxml2.tar.xz
	tar -xf libxml2.tar.xz && mv libxml2-${v_libxml2} libxml2 && rm libxml2.tar.xz
fi

# libogg
if [ ! -d libogg ]; then
	fetch "https://github.com/xiph/ogg/releases/download/v${v_libogg}/libogg-${v_libogg}.tar.gz" libogg.tar.gz
	tar -xf libogg.tar.gz && mv libogg-${v_libogg} libogg && rm libogg.tar.gz
fi

# libvorbis
if [ ! -d libvorbis ]; then
	fetch "https://github.com/xiph/vorbis/releases/download/v${v_libvorbis}/libvorbis-${v_libvorbis}.tar.gz" libvorbis.tar.gz
	tar -xf libvorbis.tar.gz && mv libvorbis-${v_libvorbis} libvorbis && rm libvorbis.tar.gz
fi

# libvpx (meson port, same pinned tarball as libmpv-darwin-build-upgrade)
if [ ! -d libvpx ]; then
	fetch "https://gitlab.freedesktop.org/gstreamer/meson-ports/libvpx/-/archive/90d26fac0d895969a82cd873ad36e39737104c44/libvpx-v1.13.0.tar.gz" libvpx.tar.gz
	mkdir libvpx && tar -xf libvpx.tar.gz -C libvpx --strip-components=1 && rm libvpx.tar.gz
fi

# libx264
[ ! -d libx264 ] && git clone --depth 1 https://code.videolan.org/videolan/x264.git --branch master libx264

# ffmpeg
if [ ! -d ffmpeg ]; then
	fetch "https://ffmpeg.org/releases/ffmpeg-${v_ffmpeg}.tar.xz" ffmpeg.tar.xz || \
		fetch "https://www.mirrorservice.org/sites/ffmpeg.org/releases/ffmpeg-${v_ffmpeg}.tar.xz" ffmpeg.tar.xz
	tar -xf ffmpeg.tar.xz && mv ffmpeg-${v_ffmpeg} ffmpeg && rm ffmpeg.tar.xz
fi

# freetype2
if [ ! -d freetype ]; then
	fetch "https://downloads.sourceforge.net/project/freetype/freetype2/${v_freetype}/freetype-${v_freetype}.tar.xz" freetype.tar.xz
	tar -xf freetype.tar.xz && mv freetype-${v_freetype} freetype && rm freetype.tar.xz
fi

# fribidi
if [ ! -d fribidi ]; then
	fetch "https://github.com/fribidi/fribidi/releases/download/v${v_fribidi}/fribidi-${v_fribidi}.tar.xz" fribidi.tar.xz
	tar -xf fribidi.tar.xz && mv fribidi-${v_fribidi} fribidi && rm fribidi.tar.xz
fi

# harfbuzz
if [ ! -d harfbuzz ]; then
	fetch "https://github.com/harfbuzz/harfbuzz/releases/download/${v_harfbuzz}/harfbuzz-${v_harfbuzz}.tar.xz" harfbuzz.tar.xz
	tar -xf harfbuzz.tar.xz && mv harfbuzz-${v_harfbuzz} harfbuzz && rm harfbuzz.tar.xz
fi

# libass
if [ ! -d libass ]; then
	fetch "https://github.com/libass/libass/releases/download/${v_libass}/libass-${v_libass}.tar.xz" libass.tar.xz
	tar -xf libass.tar.xz && mv libass-${v_libass} libass && rm libass.tar.xz
fi

# libudfread
if [ ! -d libudfread ]; then
	fetch "https://download.videolan.org/pub/videolan/libudfread/libudfread-${v_libudfread}.tar.xz" libudfread.tar.xz
	tar -xf libudfread.tar.xz && mv libudfread-${v_libudfread} libudfread && rm libudfread.tar.xz
fi

# libbluray
if [ ! -d libbluray ]; then
	fetch "https://code.videolan.org/videolan/libbluray/-/archive/${v_libbluray}/libbluray-${v_libbluray}.tar.bz2" libbluray.tar.bz2
	tar -xf libbluray.tar.bz2 && mv libbluray-${v_libbluray} libbluray && rm libbluray.tar.bz2
fi

# libplacebo
if [ ! -d libplacebo ]; then
	fetch "https://code.videolan.org/videolan/libplacebo/-/archive/v${v_libplacebo}/libplacebo-v${v_libplacebo}.tar.bz2" libplacebo.tar.bz2
	tar -xf libplacebo.tar.bz2 && mv libplacebo-v${v_libplacebo} libplacebo && rm libplacebo.tar.bz2
fi

# glslang (static SPIR-V compiler for libplacebo's Vulkan backend)
if [ ! -d glslang ]; then
	fetch "https://github.com/KhronosGroup/glslang/archive/refs/tags/${v_glslang}.tar.gz" glslang.tar.gz
	tar -xf glslang.tar.gz && mv glslang-${v_glslang} glslang && rm glslang.tar.gz
fi

# Vulkan-Headers (1.4.363.0: mpv 0.42 requires >= 1.4.309, libplacebo requires VK_VERSION_1_4)
if [ ! -d vulkan_headers ]; then
	fetch "https://github.com/KhronosGroup/Vulkan-Headers/archive/refs/tags/vulkan-sdk-${v_vulkan_headers}.tar.gz" vulkan_headers.tar.gz
	tar -xf vulkan_headers.tar.gz && mv Vulkan-Headers-vulkan-sdk-${v_vulkan_headers} vulkan_headers && rm vulkan_headers.tar.gz
fi

# libplacebo 3rdparty submodules (not shipped in source archives)
if [ ! -d fast_float ]; then
	fetch "https://github.com/fastfloat/fast_float/archive/refs/tags/v${v_fast_float}.tar.gz" fast_float.tar.gz
	tar -xf fast_float.tar.gz && mv fast_float-${v_fast_float} fast_float && rm fast_float.tar.gz
fi

if [ ! -d glad ]; then
	fetch "https://github.com/Dav1dde/glad/archive/refs/tags/v${v_glad}.tar.gz" glad.tar.gz
	tar -xf glad.tar.gz && mv glad-${v_glad} glad && rm glad.tar.gz
fi

if [ ! -d jinja ]; then
	fetch "https://github.com/pallets/jinja/archive/refs/tags/${v_jinja}.tar.gz" jinja.tar.gz
	tar -xf jinja.tar.gz && mv jinja-${v_jinja} jinja && rm jinja.tar.gz
fi

if [ ! -d markupsafe ]; then
	fetch "https://github.com/pallets/markupsafe/releases/download/${v_markupsafe}/MarkupSafe-${v_markupsafe}.tar.gz" markupsafe.tar.gz
	tar -xf markupsafe.tar.gz && mv MarkupSafe-${v_markupsafe} markupsafe && rm markupsafe.tar.gz
fi

# uchardet
if [ ! -d uchardet ]; then
	fetch "https://www.freedesktop.org/software/uchardet/releases/uchardet-${v_uchardet}.tar.xz" uchardet.tar.xz
	tar -xf uchardet.tar.xz && mv uchardet-${v_uchardet} uchardet && rm uchardet.tar.xz
fi

# mpv (git checkout: patch.sh applies the ordered patch series with git apply)
if [ ! -d mpv ]; then
	git clone --depth 1 --branch "$v_mpv" https://github.com/mpv-player/mpv.git mpv
fi

# media-kit-android-helper (builds the helper APK whose libs are packaged into the jars)
[ ! -d media-kit-android-helper ] && git clone --branch main https://github.com/media-kit/media-kit-android-helper.git && cd media-kit-android-helper && git reset --hard 42054e5d479f39ccbb0ae604862e2bcaf59b74c2 && cd ..

cd ..
