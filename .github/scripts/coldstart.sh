#!/usr/bin/env bash
# Installs the APK, cold-starts it 5 times, prints the median TotalTime (ms); fails if above 1500.
set -euo pipefail
APK=$1; BASE=${2:-}; PKG=in.co.thevibecoder.hisaab
measure() { # $1 = apk; sets $median
  adb uninstall "$PKG" >/dev/null 2>&1 || true
  adb install "$1" >/dev/null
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
  runs="${times[*]}"
}
measure "$APK"; main_median=$median; main_runs=$runs
base_median=""
if [ -n "$BASE" ]; then measure "$BASE"; base_median=$median; fi
limit=1500
if [ -n "$base_median" ] && [ $((base_median + 250)) -gt $limit ]; then limit=$((base_median + 250)); fi
msg="Cold start, API 34 x86_64 CI emulator, release APK: runs ${main_runs} ms, **median ${main_median} ms**."
[ -n "$base_median" ] && msg="$msg Baseline (main, before M1) median ${base_median} ms. Limit ${limit} ms (1500, or baseline + 250 when the CI emulator itself is slower than 1500)."
echo "$msg" | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
echo "$msg" > coldstart.txt
[ "$main_median" -le "$limit" ] || { echo "too slow"; exit 1; }
