#!/bin/sh
# HELP: Remove the mGBA 4x3 core. Saves are kept
# ICON: junk
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1

SHARE="${MUOS_SHARE_DIR:-/opt/muos/share}"
STORE="${MUOS_STORE_DIR:-/run/muos/storage}"
SYSTEM="Nintendo Game Boy Advance"
KEY="mgba 4x3"

UI=/opt/muos/script/var/ui.sh
if [ -z "${MGBA43_QUIET:-}" ] && [ -r "$UI" ]; then
	. "$UI"
	TASK_BEGIN "mgba_4x3_remove" "Remove mGBA 4x3"
	OK() { TASK_COMPLETE "$1"; }
else
	OK() { printf '%s\n' "$1"; }
fi

for FILE in "$SHARE/info/manifest/core.json" "$STORE/info/manifest/core.json"; do
	[ -f "$FILE" ] || continue
	TMP="$FILE.4x3.tmp"
	if jq --indent 4 --arg s "$SYSTEM" --arg k "$KEY" 'if .[$s].libretro then del(.[$s].libretro[$k]) else . end' "$FILE" >"$TMP" 2>/dev/null && [ -s "$TMP" ]; then
		mv -f "$TMP" "$FILE"
	else
		rm -f "$TMP"
	fi
	rm -f "$FILE.before-4x3"
done

rm -rf "$SHARE/core/4x3"
sync

OK "mGBA 4:3 removed. Pick a core again for any game that used it"
exit 0
