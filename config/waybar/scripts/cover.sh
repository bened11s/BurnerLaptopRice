#!/usr/bin/env bash
# Coverbild des aktiven Medien-Players für die Waybar (Modul image#cover).
# Gibt den Pfad eines gecachten Bildes passend zum laufenden Titel aus.
set -u

CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/burner-rice/waybar/cover"
mkdir -p "$CACHE" || exit 0

sep=$'\x1f'
fmt="{{status}}${sep}{{title}}${sep}{{artist}}${sep}{{album}}${sep}{{mpris:artUrl}}"
meta=$(playerctl -p playerctld metadata --format "$fmt" 2>/dev/null) || true
if [ -z "$meta" ]; then
	meta=$(playerctl metadata --format "$fmt" 2>/dev/null) || exit 0
fi

IFS=$sep read -r status title artist album url <<<"$meta"
[ "${status:-}" = "Stopped" ] && exit 0
[ -n "${url:-}" ] || exit 0

urldecode() {
	local s="${1//+/ }" out="" code
	while [[ $s == *%* ]]; do
		out+="${s%%\%*}"
		s="${s#*\%}"
		code="${s:0:2}"
		s="${s:2}"
		printf -v code "\\x$code" 2>/dev/null || code=""
		out+="$code"
	done
	printf '%s' "$out$s"
}

key_src="$url"
src=""
case "$url" in
	file://*)
		src=$(urldecode "${url#file://}")
		[ -f "$src" ] || exit 0
		key_src="$url|$(stat -c '%y' "$src" 2>/dev/null)"
		;;
	http://* | https://*) ;;
	*)
		src="$url"
		[ -f "$src" ] || exit 0
		key_src="$url|$(stat -c '%y' "$src" 2>/dev/null)"
		;;
esac

key=$(printf '%s\n' "$key_src" | md5sum | cut -d' ' -f1)
out="$CACHE/$key-sq.png"

if [ ! -s "$out" ]; then
	tmp="$CACHE/.tmp.$$.$key"
	ok=0
	if [ -n "$src" ]; then
		if cp -f "$src" "$tmp" 2>/dev/null && [ -s "$tmp" ]; then
			ok=1
		fi
	elif [ "${url#http}" != "$url" ] && command -v curl >/dev/null 2>&1; then
		if curl -fsSL --max-time 6 -o "$tmp" "$url" 2>/dev/null && [ -s "$tmp" ]; then
			ok=1
		fi
	fi
	if [ "$ok" = 1 ]; then
		if command -v magick >/dev/null 2>&1 &&
			magick "$tmp" -auto-orient -thumbnail '64x64^' -gravity center -extent 64x64 \
				"$tmp.sq.png" 2>/dev/null && [ -s "$tmp.sq.png" ]; then
			mv -f "$tmp.sq.png" "$out" 2>/dev/null || ok=0
			rm -f "$tmp" 2>/dev/null
		elif mv -f "$tmp" "$out" 2>/dev/null; then
			ok=1
		else
			ok=0
		fi
		if [ "$ok" = 1 ]; then
			find "$CACHE" -maxdepth 1 -type f \
				\( -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' -o -name '*.webp' -o -name '*.img' \) \
				-mtime +7 -delete 2>/dev/null || true
		fi
	else
		rm -f "$tmp" "$tmp.sq.png" 2>/dev/null
	fi
fi

if [ -s "$out" ]; then
	printf '%s\n' "$out"
else
	exit 0
fi
