/* Copyright (c) 2013-2016 Jeffrey Pfau
 *
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/. */
#ifndef GBA_CORE_H
#define GBA_CORE_H

#include <mgba-util/common.h>

CXX_GUARD_START

struct mCore;
struct mCore* GBACoreCreate(void);

enum GBATallVideoMode {
	GBA_TALL_VIDEO_OFF = 0,
	// Only for Pokemon Ruby, Sapphire, FireRed, LeafGreen, Emerald and games built on them
	GBA_TALL_VIDEO_AUTO,
	GBA_TALL_VIDEO_FORCE,
};

// 240x180 (4:3) output instead of 240x160. The ROM must be loaded, and the video buffer must have
// room for GBA_VIDEO_TALL_VERTICAL_PIXELS lines. Returns whether the video size changed.
bool GBACoreSetTallVideo(struct mCore* core, enum GBATallVideoMode mode, bool blackFill);
#ifndef MINIMAL_CORE
struct mCore* GBAVideoLogPlayerCreate(void);
#endif

CXX_GUARD_END

#endif
