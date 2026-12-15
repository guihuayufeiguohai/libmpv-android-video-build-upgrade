#!/bin/bash -e

. ../../include/depinfo.sh
. ../../include/path.sh

build=_build$ndk_suffix

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	rm -rf _build$ndk_suffix
	exit 0
else
	exit 255
fi

unset CC CXX # meson wants these unset

# libplacebo/glslang/Vulkan headers live in $prefix_dir (installed by
# scripts/glslang.sh, scripts/vulkan_headers.sh, scripts/libplacebo.sh).
export CPATH="$prefix_dir/include:$CPATH"
export PKG_CONFIG_PATH="$prefix_dir/lib/pkgconfig:$PKG_CONFIG_PATH"

meson setup $build --cross-file "$prefix_dir"/crossfile.txt \
	--prefer-static \
	--default-library shared \
	--prefix="$prefix_dir" \
	-Dgpl=false \
	-Dlibmpv=true \
	-Dcplayer=false \
	-Dbuild-date=true \
	-Dtests=false \
	-Dfuzzers=false \
	-Dlua=disabled \
	-Diconv=disabled \
	-Duchardet=enabled \
	-Dlibbluray=enabled \
	-Dvulkan=enabled \
	-Dgl=enabled \
	-Degl=disabled \
	-Degl-android=enabled \
	-Dandroid-media-ndk=enabled \
	-Daaudio=enabled \
	-Dopensles=enabled \
	-Daudiotrack=enabled \
	-Dshaderc=disabled \
	-Dspirv-cross=disabled \
	-Dlibarchive=disabled \
	-Dlibavdevice=disabled \
	-Ddvbin=disabled \
	-Ddvdnav=disabled \
	-Ddvda=disabled \
	-Dcdda=disabled \
	-Dcplugins=disabled \
	-Djavascript=disabled \
	-Dlcms2=disabled \
	-Djpeg=disabled \
	-Dzimg=disabled \
	-Drubberband=disabled \
	-Dvapoursynth=disabled \
	-Dvector=disabled \
	-Dsubrandr=disabled \
	-Dlibcurl=disabled \
	-Dsdl2-gamepad=disabled \
	-Duwp=disabled \
	-Dwayland=disabled \
	-Dx11=disabled \
	-Dxv=disabled \
	-Ddrm=disabled \
	-Dgbm=disabled \
	-Dvaapi=disabled \
	-Dvdpau=disabled \
	-Dcuda-hwaccel=disabled \
	-Dcuda-interop=disabled \
	-Dd3d-hwaccel=disabled \
	-Dd3d9-hwaccel=disabled \
	-Dd3d11=disabled \
	-Ddirect3d=disabled \
	-Dcocoa=disabled \
	-Dvideotoolbox-gl=disabled \
	-Dvideotoolbox-pl=disabled \
	-Dios-gl=disabled \
	-Dalsa=disabled \
	-Dcoreaudio=disabled \
	-Daudiounit=disabled \
	-Davfoundation=disabled \
	-Djack=disabled \
	-Dopenal=disabled \
	-Doss-audio=disabled \
	-Dpipewire=disabled \
	-Dpulse=disabled \
	-Dsdl2-audio=disabled \
	-Dsndio=disabled \
	-Dwasapi=disabled \
	-Dcaca=disabled \
	-Degl-angle=disabled \
	-Degl-angle-lib=disabled \
	-Degl-angle-win32=disabled \
	-Degl-drm=disabled \
	-Degl-wayland=disabled \
	-Degl-x11=disabled \
	-Dgl-cocoa=disabled \
	-Dgl-dxinterop=disabled \
	-Dgl-win32=disabled \
	-Dgl-x11=disabled \
	-Dplain-gl=disabled \
	-Dsdl2-video=disabled \
	-Dsixel=disabled \
	-Dvdpau-gl-x11=disabled \
	-Dvaapi-drm=disabled \
	-Dvaapi-wayland=disabled \
	-Dvaapi-x11=disabled \
	-Dvaapi-win32=disabled \
	-Dwin32-threads=disabled \
	-Dpthread-debug=disabled \
	-Dmacos-10-15-4-features=disabled \
	-Dmacos-11-features=disabled \
	-Dmacos-11-3-features=disabled \
	-Dmacos-12-features=disabled \
	-Dmacos-cocoa-cb=disabled \
	-Dmacos-media-player=disabled \
	-Dmacos-touchbar=disabled \
	-Dswift-build=disabled \
	-Dswift-flags= \
	-Dhtml-build=disabled \
	-Dmanpage-build=disabled \
	-Dpdf-build=disabled

# Fail loudly when a required feature was silently dropped at configure time.
echo "--- mpv feature summary ---"
grep -E '^#define HAVE_(VULKAN|LIBPLACEBO|LIBBLURAY|ANDROID_MEDIA_NDK|EGL_ANDROID|GL|UCHARDET) ' $build/config.h || true
for feature in VULKAN LIBPLACEBO LIBBLURAY ANDROID_MEDIA_NDK EGL_ANDROID GL UCHARDET; do
	if ! grep -qE "^#define HAVE_$feature +1" $build/config.h; then
		echo "error: mpv was configured without $feature" >&2
		exit 1
	fi
done

ninja -C $build -j$cores
DESTDIR="$prefix_dir" ninja -C $build install

ln -sf "$prefix_dir"/lib/libmpv.so "$native_dir"
