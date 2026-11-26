#!/usr/bin/env bash
# ==============================================================================
# Script: cyber-hud.sh
# Purpose: Lightweight telemetry provider for tmux status bar on fedora-workstation
# ==============================================================================
set -euo pipefail

# 1. CPU Load (1-minute average from /proc/loadavg)
read -r cpu_load _ < /proc/loadavg

# 2. RAM Usage (Used / Total GiB from /proc/meminfo)
mem_used=$(awk '
    /^MemTotal:/ { total=$2 }
    /^MemAvailable:/ { avail=$2 }
    END { printf "%.1f/%.0fG", (total-avail)/1048576, total/1048576 }
' /proc/meminfo)

# 3. NVIDIA GPU Temp (fast query, fallback to N/A if unavailable)
gpu_temp=""
if command -v nvidia-smi >/dev/null 2>&1; then
    t=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1 || true)
    if [[ -n "$t" ]]; then
        gpu_temp="GPU:${t}°C │ "
    fi
fi

# 4. Rootless Podman active container count
pod_count=0
if command -v podman >/dev/null 2>&1; then
    pod_out=$(podman ps -q 2>/dev/null || true)
    if [[ -n "$pod_out" ]]; then
        pod_count=$(printf "%s\n" "$pod_out" | wc -l)
    fi
fi

printf "CPU:%s │ RAM:%s │ %sPODS:%s" "$cpu_load" "$mem_used" "$gpu_temp" "$pod_count"
