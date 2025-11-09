#!/bin/bash

# Directory to create files
DIR="/data/files_${DATE_STR1}"
mkdir -p "$DIR"

# Today's date formats
DATE_STR1=$(date +"%d_%m_%Y")    # e.g., 04_11_2025
DATE_STR2=$(date +"%-d_%b_%Y")   # e.g., 4_Nov_2025

# List of base file names
FILES1=(
  "SR_NW_2024114"
  "SR_202475"
  "SR_2023113_BC"
  "SR_2023113_FLX"
  "SR_NW_202470_4G_TRADE_ADDITION"
  "SR_202474_REGIONAL_RED"
  "Network-202473-Cash Regional"
  "SR_2024170_Regional_base"
  "SR_81845_MI_DAILY_TRAFFIC"
  "SR_NW_2024112_MI_MTD"
  "SR_2024204_USG"
)

FILES2=(  
  "Telecom Samples Diff Per SubRegion Android"
  "Telecom Samples Diff Per SubRegion IOS"
  "Orange Samples Diff Per SubRegion Android"
  "Orange Samples Diff Per SubRegion IOS"
  "Etisalat Samples Diff Per SubRegion Android"
  "Etisalat Samples Diff Per SubRegion IOS"
  "Competitors Market Share per subregion")

echo "Creating test files in $DIR..."

for base in "${FILES1[@]}"; do
  # Pattern 1: <base> - DD_MM_YYYY
  file1="${DIR}/${base} - ${DATE_STR1}.txt"
  touch "$file1"
  echo "Created: $file1"
done

for base in "${FILES2[@]}"; do
  # Pattern 2: <base>_D_MMM_YYYY
  file2="${DIR}/${base}_${DATE_STR2}.txt"
  touch "$file2"
  echo "Created: $file2"
done

echo "All test files created successfully!"
