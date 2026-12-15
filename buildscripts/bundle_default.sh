# --------------------------------------------------
set -euxo pipefail

. ./include/archs.sh

if [ -d "deps" ]; then
  sudo rm -r deps
fi
if [ -d "prefix" ]; then
  sudo rm -r prefix
fi

./download.sh
./patch.sh

# --------------------------------------------------

if [ -f "scripts/ffmpeg" ]; then
  rm scripts/ffmpeg.sh
fi
cp flavors/default.sh scripts/ffmpeg.sh

# --------------------------------------------------

./build.sh

zip -r debug-symbols-default.zip prefix/*/lib

. ./include/depinfo.sh
for _pair in "${ARCH_PAIRS[@]}"; do
  _abi=${_pair%%:*}
  ./sdk/android-sdk-linux/ndk/$v_ndk/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip --strip-all prefix/$_abi/usr/local/lib/libmpv.so
done

# --------------------------------------------------

cd deps/media-kit-android-helper

sudo chmod +x gradlew
./gradlew assembleRelease

unzip -o app/build/outputs/apk/release/app-release.apk -d app/build/outputs/apk/release


for _pair in "${ARCH_PAIRS[@]}"; do
  _abi=${_pair%%:*}
  cp ../../prefix/$_abi/usr/local/lib/libmpv.so app/build/outputs/apk/release/lib/$_abi
done

cd app/build/outputs/apk/release

for _pair in "${ARCH_PAIRS[@]}"; do
  _abi=${_pair%%:*}
  zip -r default-$_abi.jar lib/$_abi/*.so
done


md5sum *.jar

cd ../../../../../../..

mkdir -p artifacts/default
cp deps/media-kit-android-helper/app/build/outputs/apk/release/default-*.jar artifacts/default/
