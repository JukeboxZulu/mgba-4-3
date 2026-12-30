#!/bin/sh
# Run once by the Archive Manager after the files are in place
chmod 755 /opt/muos/share/core/4x3/mgba_libretro.so "/opt/muos/share/task/mGBA 4x3/"*.sh
MGBA43_QUIET=1 exec sh "/opt/muos/share/task/mGBA 4x3/Add mGBA 4x3.sh"
