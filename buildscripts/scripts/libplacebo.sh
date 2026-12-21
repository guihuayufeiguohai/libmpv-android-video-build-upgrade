#!/bin/bash -e

. ../../include/depinfo.sh
. ../../include/path.sh

build=_build$ndk_suffix

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	rm -rf "$build"
	exit 0
else
	exit 255
fi

# libplacebo 7.387.0 (hard requirement of mpv 0.42). Built static with both
# Vulkan (gpu-context=androidvk, HDR swapchain) and OpenGL ES (gpu-context=android
# + hwdec=mediacodec zero-copy) backends, plus glslang for runtime SPIR-V.
if [ ! -f .android_ready ]; then
	rm -rf 3rdparty/fast_float 3rdparty/glad 3rdparty/jinja 3rdparty/markupsafe 3rdparty/Vulkan-Headers
	cp -r ../fast_float 3rdparty/fast_float
	cp -r ../glad 3rdparty/glad
	cp -r ../jinja 3rdparty/jinja
	cp -r ../markupsafe 3rdparty/markupsafe
	cp -r ../vulkan_headers 3rdparty/Vulkan-Headers

	# Same glslang lookup fixes as libmpv-darwin-build-upgrade: point
	# find_library() at the -Dvulkan-sdk prefix.
	sed -i "s|find_library('glslang', required: required, static: static)|find_library('glslang', required: required, static: static, dirs: vulkan_lib_dirs)|" src/glsl/meson.build
	sed -i "s|find_library('glslang-default-resource-limits', required: false)|find_library('glslang-default-resource-limits', required: false, static: true, dirs: [get_option('vulkan-sdk') / 'lib'])|" src/glsl/meson.build

	# PQ must map to absolute black on the HDR passthrough path (same
	# regression fix as darwin's mk-pkg-libplacebo360).
	patch -p1 < ../../patches/libplacebo/libplacebo-7.387-pq-black.patch

	# Android Y2Y zero-copy: add a PL_SAMPLER_EXTERNAL_Y2Y sampler type that
	# samples external OES textures as raw (y, u, v) via GL_EXT_YUV_target's
	# __samplerExternal2DY2YEXT instead of the implicit YUV->RGB conversion.
	patch -p1 < ../../patches/libplacebo/libplacebo-7.387-external-y2y.patch

	# Disable libplacebo's dynamic tone map target: its exposure sweep uses
	# DV L1 avg_pq as scene_avg, which makes the overall picture brightness
	# pulse for several seconds at a time on Dolby Vision P8 content.
	patch -p1 < ../../patches/libplacebo/libplacebo-7.387-disable-dynamic-tonemap.patch

	# Expose DV RPU profile / full-range flags in pl_dovi_metadata so mpv's
	# legacy vo_gpu can tell Profile 5 (IPT-PQ-C2) from Profile 8 (HDR10 base).
	patch -p1 < ../../patches/libplacebo/libplacebo-7.387-dovi-p5-profile.patch

	# Keep Dolby Vision Profile 8 on static HDR10 tone mapping: do not feed
	# its dynamic L1 max/avg_pq into the generic tone mapper's CIE-Y input
	# range (otherwise the picture re-normalises and pumps as L1 changes).
	# Profile 5 keeps the L1 reference.
	patch -p1 < ../../patches/libplacebo/libplacebo-7.387-dovi-p8-static-tonemap.patch

	# Dolby Vision fast path (opt-in via --dovi-fast-path): tone map DV
	# per-channel in PQ RGB instead of doing the IPT round trip, and replace
	# the gamut 3DLUT with a single primaries matrix. The shader branch is
	# gated on pl_color_map_params.dovi_fast_path, which mpv only sets for
	# PL_COLOR_SYSTEM_DOLBYVISION frames, so HDR10/HLG/HDR10+/SDR are
	# byte-for-byte unaffected.
	patch -p1 < ../../patches/libplacebo/libplacebo-7.387-dovi-fast-path.patch

	# Fixed HDR target exposure boost (--tone-mapping-exposure E on an HDR
	# target): scale linear light by E and roll highlights back into the
	# display peak by tone-mapping into peak/E. Keeps colour ratios (warm
	# balance) and soft highlight roll-off, unlike a PQ-domain gamma lift.
	patch -p1 < ../../patches/libplacebo/libplacebo-7.387-hdr-target-exposure.patch

	touch .android_ready
fi

unset CC CXX # meson wants these unset

export CPATH="$prefix_dir/include:$CPATH"
export CFLAGS="-I$prefix_dir/include $CFLAGS"
export CXXFLAGS="-I$prefix_dir/include $CXXFLAGS"
export PKG_CONFIG_PATH="$prefix_dir/lib/pkgconfig:$PKG_CONFIG_PATH"

meson setup $build --cross-file "$prefix_dir"/crossfile.txt \
	-Ddemos=false \
	-Dtests=false \
	-Dbench=false \
	-Dfuzz=false \
	-Dvulkan=enabled \
	-Dvk-proc-addr=enabled \
	-Dvulkan-registry="$prefix_dir/share/vulkan/registry/vk.xml" \
	-Dvulkan-sdk="$prefix_dir" \
	-Dopengl=enabled \
	-Dgl-proc-addr=enabled \
	-Dglslang=enabled \
	-Dshaderc=disabled \
	-Dlcms=disabled \
	-Ddovi=enabled \
	-Dlibdovi=disabled \
	-Dunwind=disabled \
	-Dxxhash=disabled \
	-Dprefer_static=true \
	-Ddefault_library=static

ninja -C $build -j$cores
DESTDIR="$prefix_dir" ninja -C $build install

# libplacebo.pc only lists -lplacebo; meson's pkg-config --static does not
# emit the static glslang/C++ runtime link line on Android. Append it so
# mpv's C linker (which does not add libc++ automatically) resolves
# everything, in dependency order.
cat >> "$prefix_dir/lib/pkgconfig/libplacebo.pc" <<EOF
Libs.private: -lc++_static -lc++abi -lvulkan -lm -ldl
EOF

echo "--- libplacebo.pc feature variables ---"
grep '^pl_has_' "$prefix_dir/lib/pkgconfig/libplacebo.pc" || true
for var in pl_has_vulkan pl_has_vk_proc_addr pl_has_opengl pl_has_glslang pl_has_dovi; do
	if ! grep -qE "^$var *= *1$" "$prefix_dir/lib/pkgconfig/libplacebo.pc"; then
		echo "error: libplacebo was built without $var" >&2
		exit 1
	fi
done
