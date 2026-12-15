# shellcheck shell=bash
# Maps build.sh arch names (TARGET_ARCHS) to Android ABI names.
# Defaults to all four ABIs when TARGET_ARCHS is unset/empty.
if [ -z "$TARGET_ARCHS" ]; then
  TARGET_ARCHS="armv7l arm64 x86 x86_64"
fi

ARCH_PAIRS=()
for _arch in $TARGET_ARCHS; do
  case "$_arch" in
    armv7l) ARCH_PAIRS+=("armeabi-v7a:armv7l") ;;
    arm64) ARCH_PAIRS+=("arm64-v8a:arm64") ;;
    x86) ARCH_PAIRS+=("x86:x86") ;;
    x86_64) ARCH_PAIRS+=("x86_64:x86_64") ;;
    *) echo "Unknown TARGET_ARCHS entry: $_arch" >&2; exit 1 ;;
  esac
done
