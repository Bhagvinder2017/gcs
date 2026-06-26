// Google Play 16 KB page size (required for targetSdk 35+)
// - Install Qt 6.10.1+ android_arm64_v8a (6.8.3 will be REJECTED by Play Console)
// - Use NDK r27c: $HOME/Library/Android/sdk/ndk/27.2.12479018
// - Pass -DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON to qt-cmake
// - Clean rebuild: rm -rf build-android-release && reconfigure
// Verify: llvm-readelf -l lib.so | grep LOAD   (align must be 0x4000)

// App version (cmake/CustomOptions.cmake: QGC_APP_VERSION_OVERRIDE)
//   1.0.0 -> versionName 1.0.0, versionCode 661000000 (arm64)
// Bump patch/minor/major for each Play Store upload (versionCode must always increase).

//Release build

cd /Users/mukul/Documents/HelloGCS/qgroundcontrol

export ANDROID_SDK_ROOT="$HOME/Library/Android/sdk"
export ANDROID_NDK_ROOT="$HOME/Library/Android/sdk/ndk/27.2.12479018"
export JAVA_HOME=$(/usr/libexec/java_home -v 17)

export QT_ANDROID_KEYSTORE_PATH="$HOME/keystores/hellogeo-upload.jks"
export QT_ANDROID_KEYSTORE_ALIAS="hellogeo_upload"
export QT_ANDROID_KEYSTORE_STORE_PASS="YOUR_STORE_PASSWORD"
export QT_ANDROID_KEYSTORE_KEY_PASS="YOUR_KEY_PASSWORD"

rm -rf build-android-release

~/Qt/6.10.1/android_arm64_v8a/bin/qt-cmake \
  -S . \
  -B build-android-release \
  -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DQT_HOST_PATH="$HOME/Qt/6.10.1/macos" \
  -DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON \
  -DQT_ANDROID_ABIS="arm64-v8a" \
  -DQT_ANDROID_SIGN_APK=ON \
  -DQT_ANDROID_SIGN_AAB=ON \
  -DQGC_ANDROID_PACKAGE_NAME="com.hellogeo.gcs" \
  -DANDROID_SDK_ROOT="$ANDROID_SDK_ROOT" \
  -DANDROID_NDK="$ANDROID_NDK_ROOT"

cmake --build build-android-release --parallel 8
cmake --build build-android-release --target aab

# Play Store upload file:
# build-android-release/android-build/build/outputs/bundle/release/android-build-release-signed.aab




//Debug build


cd /Users/mukul/Documents/HelloGCS/qgroundcontrol

export ANDROID_SDK_ROOT="$HOME/Library/Android/sdk"
export ANDROID_NDK_ROOT="$HOME/Library/Android/sdk/ndk/27.2.12479018"
export JAVA_HOME=$(/usr/libexec/java_home -v 17)

~/Qt/6.10.1/android_arm64_v8a/bin/qt-cmake \
  -S . \
  -B build-android \
  -G Ninja \
  -DCMAKE_BUILD_TYPE=Debug \
  -DQT_HOST_PATH="$HOME/Qt/6.10.1/macos" \
  -DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON \
  -DQT_ANDROID_ABIS="arm64-v8a" \
  -DQT_ANDROID_SIGN_APK=OFF \
  -DANDROID_SDK_ROOT="$ANDROID_SDK_ROOT" \
  -DANDROID_NDK="$ANDROID_NDK_ROOT"

cmake --build build-android --parallel 8

adb install -r -d build-android/android-build/build/outputs/apk/debug/android-build-debug.apk
adb shell am start -n com.hellogeo.gcs/org.mavlink.qgroundcontrol.QGCActivity