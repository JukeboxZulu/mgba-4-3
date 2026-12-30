#!/bin/sh
# Builds the libretro core for 64-bit ARM handhelds and packs it as a MustardOS
# archive: dist/mgba-4x3-andromeda.muxupd
#
# Needs make, zip and Zig (https://ziglang.org, or "pip install ziglang"). Zig is
# used as the cross compiler because it can target the old glibc on the device.
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
DIST="$ROOT/dist"
OUT="$DIST/mgba-4x3-andromeda.muxupd"
TARGET="-target aarch64-linux-gnu.2.28 -mcpu=cortex_a53"
JOBS=$(nproc 2>/dev/null || echo 2)

if command -v zig >/dev/null 2>&1; then
	ZIG=zig
elif python3 -m ziglang version >/dev/null 2>&1; then
	ZIG="python3 -m ziglang"
else
	echo "Zig was not found. Install it, or run: pip install ziglang" >&2
	exit 1
fi
for TOOL in make zip sha256sum; do
	command -v "$TOOL" >/dev/null 2>&1 || { echo "$TOOL was not found" >&2; exit 1; }
done

cd "$ROOT"
make -f Makefile.libretro clean >/dev/null
make -f Makefile.libretro platform=unix -j"$JOBS" \
	CC="$ZIG cc $TARGET" CXX="$ZIG c++ $TARGET" AR="$ZIG ar"

STAGE=$(mktemp -d)
trap 'rm -rf "$STAGE"' EXIT
cp -R muos/package/opt "$STAGE/"
mkdir -p "$STAGE/opt/muos/share/core/4x3"
# Optional: makes the file about a third smaller
CORE="$STAGE/opt/muos/share/core/4x3/mgba_libretro.so"
cp mgba_libretro.so "$CORE"
for STRIP in aarch64-linux-gnu-strip llvm-strip; do
	if command -v "$STRIP" >/dev/null 2>&1; then
		"$STRIP" --strip-unneeded "$CORE"
		break
	fi
done
chmod 755 "$CORE" "$STAGE/opt/update.sh" "$STAGE/opt/muos/share/task/mGBA 4x3/"*.sh

mkdir -p "$DIST"
rm -f "$OUT"
cd "$STAGE"
find opt -type f -exec sha256sum {} + | sort -k 2 >manifest.sha256
zip -q -X -D -r "$OUT" opt manifest.sha256
echo "Built $OUT"
