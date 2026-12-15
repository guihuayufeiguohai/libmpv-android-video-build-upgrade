#!/bin/bash -e

. ../../include/depinfo.sh
. ../../include/path.sh

build=_build$ndk_suffix

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	rm -rf $build
	exit 0
else
	exit 255
fi

unset CC CXX # meson wants these unset

meson setup $build --cross-file "$prefix_dir"/crossfile.txt \
	-Dtests=disabled -Ddocs=disabled -Dutilities=disabled -Dsubset=disabled \
	-Dglib=disabled -Dgobject=disabled -Dcairo=disabled -Dicu=disabled \
	-Dfreetype=disabled -Draster=disabled -Dvector=disabled -Dgpu=disabled \
	-Dpng=disabled -Dzlib=disabled

ninja -C $build -j$cores
DESTDIR="$prefix_dir" ninja -C $build install
