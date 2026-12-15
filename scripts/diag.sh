#!/bin/bash
# MagicActions が消えた・固まった直後に実行する診断スクリプト。
#   ./scripts/diag.sh        # 直近 3 時間を収集
#   ./scripts/diag.sh 6h     # 期間を指定
# 結果は build/diag/<日時>/ に保存する（build/ は git 管理外）。
set -u
cd "$(dirname "$0")/.."
SPAN="${1:-3h}"
OUT="build/diag/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"

{
  echo "== collected: $(date)  span: $SPAN"
  echo "== process"; pgrep -lx MagicActions || echo "NOT RUNNING"
  echo "== codesign"; codesign --verify --deep --strict /Applications/MagicActions.app && echo SIGN_OK
  echo "== secure input (holder)"
  pid=$(ioreg -l -w 0 | grep -o 'kCGSSessionSecureInputPID"=[0-9]*' | head -1 | grep -o '[0-9]*$')
  if [ -n "$pid" ]; then ps -p "$pid" -o pid=,comm= || echo "pid $pid (exited)"; else echo "off"; fi
  echo "== crash reports"; ls -lt ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i magic || echo "none"
} > "$OUT/summary.txt" 2>&1

# 設定ファイルと、設定画面・トラックパッドに関わるシステム設定
cp ~/Library/Application\ Support/MagicActions/config.json "$OUT/config.json" 2>/dev/null
defaults read com.hirano.magicactions.app > "$OUT/app-defaults.txt" 2>&1
{
  echo "== built-in / magic trackpad gestures"
  defaults read com.apple.AppleMultitouchTrackpad 2>&1
  echo "== bluetooth trackpad gestures"
  defaults read com.apple.driver.AppleBluetoothMultitouch.trackpad 2>&1
  echo "== accessibility three-finger drag"
  defaults read com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag 2>&1
  echo "== displays"
  system_profiler SPDisplaysDataType 2>/dev/null | grep -E "^\s+(.+):$|Resolution|Main Display|Online"
} > "$OUT/system-settings.txt"

# 固まっている場合に、どこで止まっているかを記録する
pgrep -x MagicActions >/dev/null && sample MagicActions 3 -file "$OUT/sample.txt" >/dev/null 2>&1

# アプリ自身のログ（終了処理・自前の NSLog など）。定期的な権限確認の行は除外する
log show --last "$SPAN" --style compact --predicate 'process == "MagicActions"' 2>/dev/null \
  | grep -v -E "TCCAccessRequest|Loading Preferences|per-app-access" > "$OUT/app.log"

# OS 側から見た終了理由（runningboardd / launchd / loginwindow などが MagicActions に触れた行）
log show --last "$SPAN" --style compact \
  --predicate 'process != "MagicActions" AND (eventMessage CONTAINS[c] "magicactions")' 2>/dev/null \
  > "$OUT/system.log"

echo "saved: $OUT"
