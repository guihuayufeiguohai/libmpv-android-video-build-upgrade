#!/bin/bash -e

. ../../include/depinfo.sh
. ../../include/path.sh

if [ "$1" == "build" ]; then
	true
elif [ "$1" == "clean" ]; then
	exit 0
else
	exit 255
fi

mkdir -p "$prefix_dir/include" "$prefix_dir/share/vulkan/registry" "$prefix_dir/lib/pkgconfig"

# Headers (Vulkan 1.4.363: mpv 0.42 requires >= 1.4.309, libplacebo checks
# VK_VERSION_1_4). include/vk_video/ is included unconditionally by 1.4 headers.
rm -rf "$prefix_dir/include/vulkan" "$prefix_dir/include/vk_video"
cp -r ../../deps/vulkan_headers/include/vulkan "$prefix_dir/include/"
cp -r ../../deps/vulkan_headers/include/vk_video "$prefix_dir/include/"
cp ../../deps/vulkan_headers/registry/vk.xml "$prefix_dir/share/vulkan/registry/vk.xml"

cat > "$prefix_dir/lib/pkgconfig/vulkan.pc" <<EOF
prefix=$prefix_dir
includedir=\${prefix}/include
Name: vulkan
Description: Vulkan headers and Android loader stub
Version: ${v_vulkan_headers}
Cflags: -I\${includedir}
Libs: -lvulkan
EOF

test -f "$prefix_dir/include/vulkan/vulkan_core.h"
test -f "$prefix_dir/include/vk_video/vulkan_video_codec_h264std.h"
grep -q 'define VK_HEADER_VERSION 363' "$prefix_dir/include/vulkan/vulkan_core.h"
