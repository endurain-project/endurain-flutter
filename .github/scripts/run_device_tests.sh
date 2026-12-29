#!/usr/bin/env bash
# Runs the on-device tests on a booted Android emulator or iOS simulator:
#
#   run_device_tests.sh android emulator-5554
#   run_device_tests.sh ios <simulator UDID>
#
# The recording tests use the native recorder, so this first gives the app the
# location access a test cannot tap, and moves the device along a street for as
# long as the tests run. `flutter test` installs over the app installed here,
# which keeps the access.
set -euo pipefail

platform="$1"
device="$2"
app_id=com.endurain.endurain
test=integration_test/app_flow_test.dart

# A run north at 3 m/s, one position a second. The simulator follows waypoints
# itself; the emulator takes one position at a time, and needs the speed too
# (5.8 knots, after the altitude and satellites): without it the recorder sees
# someone standing still and pauses.
run_android() {
  local step=0
  while true; do
    adb -s "$device" emu geo fix -8.6110 \
      "$(awk -v step="$step" 'BEGIN { printf "%.6f", 41.1496 + step * 0.000027 }')" \
      100 10 5.8 > /dev/null
    step=$((step + 1))
    sleep 1
  done
}

case "$platform" in
  android)
    flutter build apk --debug --target "$test"
    adb -s "$device" install -r build/app/outputs/flutter-apk/app-debug.apk
    for permission in ACCESS_FINE_LOCATION ACCESS_COARSE_LOCATION; do
      adb -s "$device" shell pm grant "$app_id" "android.permission.$permission"
    done
    run_android &
    trap 'kill "$!"' EXIT
    ;;
  ios)
    flutter build ios --simulator --debug --target "$test" -d "$device"
    xcrun simctl install "$device" build/ios/iphonesimulator/Runner.app
    xcrun simctl privacy "$device" grant location "$app_id"
    xcrun simctl location "$device" start --speed=3 --interval=1 \
      41.1496,-8.6110 41.2496,-8.6110
    trap 'xcrun simctl location "$device" clear' EXIT
    ;;
  *)
    echo "Unknown platform $platform" >&2
    exit 1
    ;;
esac

flutter test "$test" -d "$device" --reporter expanded
