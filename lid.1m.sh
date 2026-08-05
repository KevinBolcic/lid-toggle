#!/bin/bash
# SwiftBar plugin: shows lid stay-awake state in the menu bar, click to toggle.
# Refreshes every minute (interval is in the filename, per SwiftBar convention).
cur=$(pmset -g | awk '/SleepDisabled/ {print $2}')

# Safety: if running on battery at <=25%, re-enable normal sleep so the
# machine doesn't drain to zero with the lid closed.
batt=$(pmset -g batt)
pct=$(echo "$batt" | grep -oE '[0-9]+%' | tr -d '%')
if [ "$cur" = "1" ] && echo "$batt" | grep -q "Battery Power" && [ "${pct:-100}" -le 25 ]; then
  sudo pmset -a disablesleep 0
  cur=0
  osascript -e 'display notification "Battery ≤25% — lid-closed sleep re-enabled" with title "Lid Toggle"'
fi

if [ "$cur" = "1" ]; then
  echo "☕ ON"
  echo "---"
  echo "Stays awake (lid closed) — ON"
else
  echo "💤 OFF"
  echo "---"
  echo "Normal sleep — OFF"
fi
echo "Toggle | bash=$HOME/bin/lidtoggle terminal=false refresh=true"
