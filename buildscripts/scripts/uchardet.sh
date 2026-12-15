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

# uchardet 0.0.8: charset detection for subtitles (parity with darwin's
# -Duchardet=enabled). Build only the static library target; the test binary
# is not installed and would link C against a C++ archive.
cmake -S . -B "$build" -G Ninja \
	-DCMAKE_TOOLCHAIN_FILE="$ndk_root/build/cmake/android.toolchain.cmake" \
	-DANDROID_ABI="$prefix_name" \
	-DANDROID_PLATFORM=android-24 \
	-DANDROID_STL=c++_static \
	-DCMAKE_BUILD_TYPE=Release \
	-DCMAKE_INSTALL_PREFIX=/usr/local \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DBUILD_BINARY=OFF \
	-DBUILD_SHARED_LIBS=OFF \
	-DCHECK_SSE2=OFF \
	-DCMAKE_POLICY_VERSION_MINIMUM=3.5

cmake --build "$build" --target libuchardet --parallel "$cores"
cmake --install "$build" --prefix "$prefix_dir"

test -f "$prefix_dir/lib/libuchardet.a"
test -f "$prefix_dir/lib/pkgconfig/uchardet.pc"
