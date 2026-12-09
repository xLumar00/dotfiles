#!/bin/bash

# ====================================================================================================
# recent_errors.sh
# Write recent boot errors to a log file.
# ====================================================================================================

# Optional number of log lines (default: 200).
LINES="${1:-200}"
LOG_DIR="$HOME/.config/admin/logs"
FILE="$LOG_DIR/recent_errors.log"

# Create the log directory and write the report.
mkdir -p "$LOG_DIR" || exit 1

{
  printf '# %s boot %s\n' "$(date +'%Y-%m-%d %H:%M:%S')" "$(cut -d- -f1 /proc/sys/kernel/random/boot_id)"
  journalctl -b -p err -n "$LINES" --no-pager -o short-iso
} >"$FILE"

echo "$FILE ($(wc -l <"$FILE") lines)"

# ====================================================================================================
