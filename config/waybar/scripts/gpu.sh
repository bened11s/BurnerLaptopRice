#!/usr/bin/env bash
# GPU-Auslastung für die waybar (NVIDIA via nvidia-smi).
val=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1 | tr -d ' ')
if [ -n "$val" ]; then
	printf '󰢮 %s%%\n' "$val"
else
	printf '󰢮 --\n'
fi
