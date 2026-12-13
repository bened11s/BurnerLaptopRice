#!/usr/bin/env bash
# Lautstaerke (BurnerLaptopRice)
set -euo pipefail

case "${1:-}" in
--inc) wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ ;;
--dec) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
--toggle) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
--toggle-mic) wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle ;;
--mic-inc) wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SOURCE@ 5%+ ;;
--mic-dec) wpctl set-volume @DEFAULT_AUDIO_SOURCE@ 5%- ;;
*) echo "usage: volume.sh --inc|--dec|--toggle|--toggle-mic|--mic-inc|--mic-dec" >&2; exit 2 ;;
esac
