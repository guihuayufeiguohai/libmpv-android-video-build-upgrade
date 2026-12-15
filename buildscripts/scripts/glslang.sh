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

# glslang 16.6.0: static SPIR-V compiler linked into libplacebo. Mirrors
# libmpv-darwin-build-upgrade's mk-pkg-glslang flags (ENABLE_OPT=OFF drops
# SPIRV-Tools; no binaries / tests / HLSL).
cmake -S . -B "$build" -G Ninja \
	-DCMAKE_TOOLCHAIN_FILE="$ndk_root/build/cmake/android.toolchain.cmake" \
	-DANDROID_ABI="$prefix_name" \
	-DANDROID_PLATFORM=android-24 \
	-DANDROID_STL=c++_static \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX=/usr/local \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DBUILD_SHARED_LIBS=OFF \
	-DENABLE_OPT=OFF \
	-DENABLE_HLSL=OFF \
	-DGLSLANG_TESTS=OFF \
	-DENABLE_GLSLANG_BINARIES=OFF \
	-DGLSLANG_ENABLE_INSTALL=ON \
	-DCMAKE_POSITION_INDEPENDENT_CODE=ON \
	-DCMAKE_POLICY_VERSION_MINIMUM=3.5

cmake --build "$build" --parallel "$cores"
cmake --install "$build" --prefix "$prefix_dir"

test -f "$prefix_dir/lib/libglslang.a"
test -f "$prefix_dir/lib/libSPIRV.a"
test -f "$prefix_dir/include/glslang/build_info.h"
