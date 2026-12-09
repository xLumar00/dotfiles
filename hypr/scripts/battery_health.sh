#!/bin/bash

# ====================================================================================================
# battery_health.sh
# Append battery health and charge readings to a CSV log.
# ====================================================================================================

# Log file and battery device.
LOG_DIR="$HOME/.config/admin/logs"
FILE="$LOG_DIR/battery_health.csv"
BAT="$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1)"

[ -n "$BAT" ] || {
  echo "No battery found." >&2
  exit 1
}

# Select the available capacity interface.
if [ -r "$BAT/energy_full" ]; then
  FULL="$(cat "$BAT/energy_full")"
  DESIGN="$(cat "$BAT/energy_full_design")"
  UNIT="uWh"
elif [ -r "$BAT/charge_full" ]; then
  FULL="$(cat "$BAT/charge_full")"
  DESIGN="$(cat "$BAT/charge_full_design")"
  UNIT="uAh"
else
  echo "Battery capacity not available." >&2
  exit 1
fi

# Calculate health and append a CSV row.
CHARGE="$(cat "$BAT/capacity")"
HEALTH="$(awk -v f="$FULL" -v d="$DESIGN" 'BEGIN { printf "%.2f", f * 100 / d }')"

mkdir -p "$LOG_DIR" || exit 1
[ -s "$FILE" ] || echo "date,health_percent,charge_percent,full,design,unit" >"$FILE"

printf '%s,%s,%s,%s,%s,%s\n' "$(date +'%Y-%m-%d %H:%M:%S')" "$HEALTH" "$CHARGE" "$FULL" "$DESIGN" "$UNIT" >>"$FILE"

echo "$HEALTH% health, $CHARGE% charge -> $FILE"

# ====================================================================================================
