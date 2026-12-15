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

unset CC CXX # meson wants these unset

# libbluray 1.5.1: static, no BD-J / tools / fonts; same flags as darwin's
# mk-pkg-libbluray (minus the darwin-only DiskArbitration patch).
meson setup $build --cross-file "$prefix_dir"/crossfile.txt \
	--prefix="$prefix_dir" \
	-Ddefault_library=static \
	-Denable_docs=false \
	-Denable_tools=false \
	-Denable_devtools=false \
	-Denable_examples=false \
	-Dbdj_jar=disabled \
	-Dfreetype=disabled \
	-Dfontconfig=disabled \
	-Dlibxml2=disabled \
	-Dembed_udfread=false

ninja -C $build -j$cores
DESTDIR="$prefix_dir" ninja -C $build install

test -f "$prefix_dir/lib/libbluray.a"
test -f "$prefix_dir/lib/pkgconfig/libbluray.pc"
