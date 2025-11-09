#!/bin/bash

# ============================================
# /usr/local/bin/service_port_monitor.sh
# Description: Monitors defined application services and ports
# ============================================

CONFIG_FILE="/etc/service_port_monitor.conf"
STATE_DIR="/var/lib/service_port_monitor"

mkdir -p "$STATE_DIR"
source "$CONFIG_FILE"

TMP_STATE="$STATE_DIR/current_state.txt"
# Initialize
: > "$TMP_STATE"

# -----------------------------
# 1. Check Services
# -----------------------------
for svc in "${SERVICES[@]}"; do
  if systemctl is-active --quiet "$svc"; then
    status=1
  else
    status=0
  fi
  echo "service_port_monitor,metric=service,service_name=${svc} status=${status}" >> "$TMP_STATE"
done

# -----------------------------
# 2. Check Ports
# -----------------------------
open_ports=$(ss -tuln | awk 'NR>1 {print $5}' | sed 's/.*://g' | sort -u )
for port in "${PORTS[@]}"; do
  if echo "$open_ports" | grep -qx "$port"; then
    status=1
  else
    status=0
  fi
  echo "service_port_monitor,metric=port,port=${port} status=${status}" >> "$TMP_STATE"
done

# -----------------------------
# 3. Output
# -----------------------------
cat "$TMP_STATE"
