#!/usr/bin/env bash
# Helligkeit (BurnerLaptopRice)
set -euo pipefail

case "${1:-}" in
--inc) brightnessctl -e4 -n2 set 5%+ ;;
--dec) brightnessctl -e4 -n2 set 5%- ;;
*) echo "usage: brightness.sh --inc|--dec" >&2; exit 2 ;;
esac
