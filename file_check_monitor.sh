#!/bin/bash

# ============================================
# /usr/local/bin/file_check_monitor.sh
# Description: Checks if daily report files exist.
# ============================================

DATE_STR1=$(date +"%d_%m_%Y")   # e.g. 04_11_2025
DATE_STR2=$(date +"%-d_%b_%Y")   # e.g. 4_Nov_2025

DIR="/data/files_${DATE_STR1}"   
HOST=$(hostname)

CONFIG_FILE="/etc/file_check_monitor.conf"
source "$CONFIG_FILE"

# -----------------------------
# 1. sanitize the file name with influx format
# -----------------------------

sanitize_tag() {
  echo "$1" | sed 's/[ ,=]/_/g'
}


# -----------------------------
# 2. Check Services
# -----------------------------

for base in "${FILES[@]}"; do
  pattern1="${base} - ${DATE_STR1}*"    # e.g. SR_202474_REGIONAL_RED - 04_11_2025
  pattern2="${base}_${DATE_STR2}*"      # e.g. Telecom Samples Diff Per SubRegion Android_4 Nov 2025

  count=$(find "$DIR" -type f \( -name "$pattern1" -o -name "$pattern2" \) | wc -l)
  
  if [ "$count" -gt 0 ]; then
    status=1
  else
    status=0
  fi

  sanitized_base=$(sanitize_tag "$base")

  # Example: file_check,host=device2,file_name=SR_202474_REGIONAL_RED status=1i
  echo "file_check,host=${HOST},file_name=${sanitized_base} status=${status}i"
done
