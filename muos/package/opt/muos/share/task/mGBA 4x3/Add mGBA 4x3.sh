#!/bin/sh
# HELP: List the mGBA 4x3 core next to the stock mGBA core
# ICON: junk
# EXECUTION_MODE: progress
# CAN_CANCEL: 0
# PROTOCOL_VERSION: 1

# Adds one entry to the Game Boy Advance core list in MustardOS 2606 (Andromeda).
# Stock cores, assignments, settings and saves are not touched.

SHARE="${MUOS_SHARE_DIR:-/opt/muos/share}"
STORE="${MUOS_STORE_DIR:-/run/muos/storage}"
SYSTEM="Nintendo Game Boy Advance"
KEY="mgba 4x3"
CORE="4x3/mgba_libretro.so"

UI=/opt/muos/script/var/ui.sh
if [ -z "${MGBA43_QUIET:-}" ] && [ -r "$UI" ]; then
	. "$UI"
	TASK_BEGIN "mgba_4x3_add" "Add mGBA 4x3"
	OK() { TASK_COMPLETE "$1"; }
	FAIL() { TASK_ERROR "mgba_4x3" "$1"; }
else
	OK() { printf '%s\n' "$1"; }
	FAIL() { printf 'Error: %s\n' "$1" >&2; }
fi

if [ ! -f "$SHARE/core/$CORE" ]; then
	FAIL "The 4x3 core file is missing. Install the package again."
	exit 1
fi

DONE=0

# A core.json in the user's storage replaces the bundled one completely, so update whichever exist
for FILE in "$SHARE/info/manifest/core.json" "$STORE/info/manifest/core.json"; do
	[ -f "$FILE" ] || continue

	TMP="$FILE.4x3.tmp"
	if jq --indent 4 --arg s "$SYSTEM" --arg k "$KEY" --arg c "$CORE" '
		if (.[$s].libretro.mgba | type) != "object" then error("no stock mGBA entry") else . end
		| .[$s].libretro[$k] = (.[$s].libretro.mgba + {name: "mGBA 4:3", core: $c})
	' "$FILE" >"$TMP" 2>/dev/null && [ -s "$TMP" ] && jq -e --arg s "$SYSTEM" --arg k "$KEY" '.[$s].libretro[$k].core' "$TMP" >/dev/null 2>&1; then
		if cmp -s "$TMP" "$FILE"; then
			rm -f "$TMP"
		else
			[ -f "$FILE.before-4x3" ] || cp -p "$FILE" "$FILE.before-4x3"
			chmod 644 "$TMP" 2>/dev/null
			mv -f "$TMP" "$FILE" || { rm -f "$TMP"; continue; }
		fi
		DONE=1
	else
		rm -f "$TMP"
	fi
done

sync

if [ "$DONE" -eq 1 ]; then
	OK "mGBA 4:3 is now in the Game Boy Advance core list"
	exit 0
fi

FAIL "This MustardOS version has no core list this script understands. Nothing was changed."
exit 1
