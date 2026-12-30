# mGBA 4:3

A version of the [mGBA](https://mgba.io) libretro core that shows Pokémon FireRed, LeafGreen, Emerald and hacks of them in true 4:3 fullscreen. There's no stretching and no cropping: you see 10 more lines of the game world above and below the usual picture.

![Left: stock mGBA with black bars. Right: this core, with more of the map visible](doc/4x3/before-after.png)

*Pokémon Unbound on a 4:3 screen. Left: stock mGBA. Right: this core.*

It is made for 4:3 handhelds such as the Anbernic RG40XXV and RG35XXSP, and comes with an installer for MustardOS that puts it next to the stock mGBA core. ROMs are not modified, and no ROMs are included here.

## How it works

The GBA outputs 240x160 pixels, which is 3:2. A 4:3 picture of the same width is 240x180, so 20 lines are missing.

- **In the overworld**, these games already keep more of the map in video memory than fits on screen, and only hide characters once they are 16 lines past the edge. The GBA just has no scanlines to show it. This core draws 10 extra lines on each side from that data. Menus that only cover part of the screen keep their size, with the map visible around them.
- **In battles and menus** there is nothing beyond the 160 lines, so the edge of the background is extended instead. You can have thin black bars there if you prefer.

The original 160 lines stay exactly as stock mGBA draws them. Emulation itself is unchanged.

## Screenshots

Stock mGBA is on the left and this core on the right, at the same moment. From top to bottom: the overworld, the pause menu and a full-screen menu.

### Pokémon Unbound

![Pokémon Unbound: overworld, pause menu and party screen in both cores](doc/4x3/unbound.png)

### Pokémon Odyssey

![Pokémon Odyssey: overworld, pause menu and bag in both cores](doc/4x3/odyssey.png)

### Pokémon Monomyth

![Pokémon Monomyth: overworld, pause menu and party screen in both cores](doc/4x3/monomyth.png)

## Compatibility

It turns on by itself for any game with the game code of FireRed, LeafGreen or Emerald, which hacks almost always keep. Hacks don't need to be supported one by one. All other games keep their normal 240x160 picture.

Tested with Emerald, Amethyst, Heart & Soul, Lazarus, Liquid Crystal, Modern Emerald, Monomyth, Odyssey, Soulgold and Unbound.

Known limits:

- A hack that rearranges the map's background layers gets extended edges in the overworld instead of more map.
- A hack with a changed game code needs the option set to *Force (Any Game)*.
- Ruby and Sapphire are not detected, and are untested with *Force*.

Tested on an Anbernic RG40XXV and RG35XXSP. The picture was also compared with stock mGBA frame by frame on a PC.

## Install on MustardOS

For MustardOS 2606 (Andromeda) on 64-bit ARM devices.

1. Download `mgba-4x3-andromeda.muxupd` from the [latest release](https://github.com/JukeboxZulu/mgba-4x3/releases/latest).
2. Copy it to the `ARCHIVE` folder on your SD card.
3. On the device, open **Applications > Archive Manager** and install it.
4. Open the content options of a game or folder, choose **Core**, and pick **mGBA 4:3** under Game Boy Advance.

Saves, save states and settings are shared with the stock mGBA core, so you can switch between the two at any time.

There are two scripts in the Task Toolkit, under *mGBA 4x3*. *Add* puts the core back in the list if a system update removed it, and *Remove* uninstalls it. Saves are kept.

## Other libretro frontends

For 64-bit ARM Linux devices, download `mgba_libretro.so` from the [latest release](https://github.com/JukeboxZulu/mgba-4x3/releases/latest). For anything else, [build it](#build). It has the same file name as the stock mGBA core, so keep a backup if you replace that one. Set the aspect ratio to **Core Provided**, and turn off integer scaling and 3:2 overlays.

## Options

| Core option | Values |
| --- | --- |
| 4:3 Fullscreen for Pokemon Games | **Auto**, disabled, Force (Any Game) |
| 4:3 Fullscreen: Battles & Menus | **Extend**, Black |

## Build

For the PC you are on:

```sh
make -f Makefile.libretro
```

For ARM64 handhelds, including the MustardOS package:

```sh
pip install ziglang   # or install Zig yourself
./muos/build.sh       # writes dist/mgba-4x3-andromeda.muxupd
```

For Android, with the NDK installed (`arm64-v8a`, or `armeabi-v7a` for 32-bit):

```sh
$ANDROID_NDK_HOME/ndk-build NDK_PROJECT_PATH="$PWD/libretro-build" \
  APP_ABI=arm64-v8a APP_PLATFORM=android-21 APP_SUPPORT_FLEXIBLE_PAGE_SIZES=true
```

RetroArch expects the resulting `libretro-build/libs/arm64-v8a/libretro.so` to be named `mgba_libretro_android.so`.

GitHub also builds all of these for every change to the code. The files are listed under *Artifacts* in each run of the [Build workflow](https://github.com/JukeboxZulu/mgba-4x3/actions/workflows/build.yml), and downloading them needs a GitHub account:

| Artifact | For |
| --- | --- |
| `mgba-4x3-muos` | MustardOS 2606 (Andromeda) installer |
| `mgba-4x3-linux-arm64` | 64-bit ARM Linux handhelds and boards |
| `mgba-4x3-linux-armhf` | 32-bit ARM Linux, with an ARMv7 processor and NEON |
| `mgba-4x3-linux-x86_64` | 64-bit Linux PCs |
| `mgba-4x3-android-arm64-v8a` | Android with 64-bit RetroArch (untested) |
| `mgba-4x3-android-armeabi-v7a` | Android with 32-bit RetroArch (untested) |

## Source layout

This is the full source of [libretro/mgba](https://github.com/libretro/mgba) with its history, based on commit [`affc86e`](https://github.com/libretro/mgba/commit/affc86e4c07b6e1e8363e0bc1c5ffb813a2e32c9). That's the revision MustardOS Andromeda ships, which keeps save states compatible.

- `src/gba/renderers/software-tall.c`: game detection and drawing of the extra lines
- `src/gba/renderers/video-software.c`, `software-mode0.c`, `common.c`: support for lines outside of the screen
- `src/gba/core.c`: video size and `GBACoreSetTallVideo`
- `src/platform/libretro/`: core options
- `muos/`: MustardOS package and build script
- `.github/workflows/build.yml`: builds for every platform above

`git diff affc86e -- src include` shows every change to the emulator. The original README is in [README_MGBA.md](README_MGBA.md).

## License and credits

mGBA is by Jeffrey Pfau (endrift) and contributors, and is available under the [Mozilla Public License 2.0](LICENSE). The changes here are under the same license. Please report problems with this version here, not to the mGBA project.

Not affiliated with mGBA, MustardOS, Nintendo or The Pokémon Company.
