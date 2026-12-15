# --------------------------------------------------
set -euxo pipefail

. ./include/archs.sh

if [ -d "deps" ]; then
  sudo rm -r deps
fi
if [ -d "prefix" ]; then
  sudo rm -r prefix
fi

export ENCODERS_GPL=1

./download.sh
./patch-encoders-gpl.sh

# --------------------------------------------------

if [ -f "scripts/ffmpeg" ]; then
  rm scripts/ffmpeg.sh
fi
cp flavors/encoders-gpl.sh scripts/ffmpeg.sh

# --------------------------------------------------

./build.sh

zip -r debug-symbols-encoders-gpl.zip prefix/*/lib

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
  zip -r encoders-gpl-$_abi.jar lib/$_abi/*.so
done


md5sum *.jar

cd ../../../../../../..

mkdir -p artifacts/encoders-gpl
cp deps/media-kit-android-helper/app/build/outputs/apk/release/encoders-gpl-*.jar artifacts/encoders-gpl/
