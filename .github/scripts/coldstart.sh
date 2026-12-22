#!/usr/bin/env bash
# Installs the APK, cold-starts it 5 times, prints the median TotalTime (ms); fails if above 1500.
set -euo pipefail
APK=$1; PKG=in.co.thevibecoder.hisaab
adb install -r "$APK" >/dev/null
adb logcat -c
times=()
for i in 1 2 3 4 5; do
  out=$(adb shell am start -W -S "$PKG/.MainActivity")
  echo "$out"
  t=$(echo "$out" | tr -d '\r' | awk '/TotalTime/ {print $2}')
  [ -n "$t" ] || { echo "no TotalTime: app did not launch"; adb logcat -d | tail -80; exit 1; }
  times+=("$t"); sleep 3
done
# still running = no crash at launch
adb shell pidof "$PKG" >/dev/null || { echo "app died after launch"; adb logcat -d | grep -E "FATAL|AndroidRuntime" -A15 | tail -60; exit 1; }
median=$(printf '%s\n' "${times[@]}" | sort -n | sed -n 3p)
msg="Cold start on API 34 x86_64 emulator (release APK): runs ${times[*]} ms, **median ${median} ms** (limit 1500)."
echo "$msg" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
echo "$msg" > coldstart.txt
[ "$median" -le 1500 ] || { echo "too slow"; exit 1; }
