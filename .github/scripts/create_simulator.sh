#!/usr/bin/env bash
# Creates and boots a fresh simulator on a runtime that matches the selected
# Xcode's simulator SDK, and writes its UDID to $GITHUB_ENV as <env-var>.
#
#   create_simulator.sh iOS SIMULATOR_UDID
#   create_simulator.sh watchOS WATCH_SIMULATOR_UDID
#
# Runner images ship simulators for several runtimes, and some of them cannot
# boot with the selected Xcode (seen: "cannot determine the runtime bundle"),
# so the job makes its own instead of picking a listed one. On iOS the iPhone
# Duo is preferred, so the resizable foldable is what the tests run on; it
# ships in a runtime of its own, so the runtime is chosen with the device.
set -euo pipefail

platform="$1"
env_var="$2"

case "$platform" in
  iOS) sdk=iphonesimulator family=iPhone preferred="iPhone Duo" ;;
  watchOS) sdk=watchsimulator family="Apple Watch" preferred="" ;;
  *) echo "Unknown platform $platform" >&2; exit 1 ;;
esac

sdk_version="$(xcrun --sdk "$sdk" --show-sdk-version)"
runtimes="$(xcrun simctl list runtimes --json)"
# Prints "<runtime id> <device type id>": the preferred device on any matching
# runtime, otherwise the last listed device of the family on the newest one.
choice="$(jq -r --arg platform "$platform" --arg version "$sdk_version" \
  --arg family "$family" --arg preferred "$preferred" '
  [.runtimes[]
    | select(.platform == $platform and .isAvailable
        and (.version == $version or (.version | startswith($version + "."))))
    | {id: .identifier,
       version: (.version | split(".") | map(tonumber)),
       types: [.supportedDeviceTypes[] | select(.productFamily == $family)]}
    | select(.types | length > 0)]
  | sort_by(.version)
  | ([.[] | . as $runtime | .types[] | select(.name == $preferred)
       | "\($runtime.id) \(.identifier)"] | last)
    // (last | if . then "\(.id) \(.types | last | .identifier)" else empty end)
  ' <<< "$runtimes")"
if [[ -z "$choice" ]]; then
  echo "No available $platform runtime with a $family device matches the $sdk $sdk_version SDK. Installed:" >&2
  jq -r '.runtimes[] | "  \(.name) (\(.identifier)) available=\(.isAvailable)"' \
    <<< "$runtimes" >&2
  exit 1
fi

read -r runtime_id device_type <<< "$choice"
udid="$(xcrun simctl create "Endurain CI $platform" "$device_type" "$runtime_id")"
echo "Created $udid: $device_type on $runtime_id"
echo "$env_var=$udid" >> "$GITHUB_ENV"
xcrun simctl boot "$udid"
