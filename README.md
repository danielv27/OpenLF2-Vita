<p align="center"><img src="dist/io.github.openlf2.OpenLF2.svg" alt="OpenLF2 logo" width="128" height="128"></p>

# OpenLF2 Vita Edition

**Little Fighter 2, made for the PlayStation Vita.** OpenLF2 Vita Edition is a fork of
[OpenLF2](https://github.com/OpenLF2/OpenLF2), the open-source reimplementation of
Little Fighter 2 v2.0a. It keeps OpenLF2's gameplay and adds a front end designed for the
Vita's 960×544 screen and buttons: native menus, the Vita's own button prompts, and fights
that fill the whole screen.

<p align="center"><img src="docs/screenshots/vita-fight.jpg" alt="A widescreen fight in the Demo mode, with each fighter's face, HP and MP in the status strip" width="960"></p>

<p align="center">
  <img src="docs/screenshots/vita-home.jpg" alt="The home screen: VS Mode, Stage Mode, championships, Battle Mode, Demo, Controls and Options" width="49%">
  <img src="docs/screenshots/vita-controls.jpg" alt="The Controls page with the Vita's buttons and the special-move inputs" width="49%">
</p>

## What's different on the Vita

- **A home screen built for the handheld.** VS, Stage, Championship, Battle and Demo
  modes, Controls and Options, all driven by the D-pad, ✕ and ○, with a hint bar at the
  bottom. No mouse cursor, no tiny desktop menus.
- **The Vita's buttons everywhere.** Prompts that the original calls "Attack" and "Jump"
  show ✕, ○ and □ instead. The Controls page lists the special-move inputs with the real
  buttons, and you remap a button by pressing the new one.
- **Widescreen fights.** The battlefield fills the screen. The status strip at the top shows
  each fighter's face next to their HP and MP bars, in place of the original's bottom text
  line.
- **Pause and fast-forward.** START pauses (SELECT on the pause bar quits to the menu);
  holding SELECT during a fight speeds it up.
- **Fixes for the Vita.** The menu freeze ([OpenLF2#11](https://github.com/OpenLF2/OpenLF2/issues/11)),
  music that plays (WMA support) and starts in milliseconds instead of ~25 seconds per
  track, faster fighter loading, the highest clocks the firmware grants games, and a log
  file at `ux0:data/OpenLF2/openlf2.log`.
- Settings the Vita can't afford (smooth motion, character shading, projected shadows,
  rumble) are switched off.

## Install on your Vita

You need a PS Vita that can run homebrew, and
[VitaShell](https://github.com/TheOfficialFloW/VitaShell/releases) or another VPK installer.

1. Download `openlf2.vpk` from this project's
   [Releases page](https://github.com/danielv27/OpenLF2-Vita-Edition/releases).
2. Copy it to the Vita and install it with VitaShell.
3. Start OpenLF2. The first time, it needs the **Little Fighter 2 v2.0a installer** for the
   game data: it offers to download it over Wi-Fi, or you can copy `LF2_v2.0a.exe` or
   `lf2_v20a_Setup.exe` to `ux0:data/OpenLF2/` yourself.

The game data is never included in the VPK. OpenLF2 reads it straight from the installer
without installing or extracting the game.

## Controls

| Button | In a fight | In the menus |
| --- | --- | --- |
| D-pad | Move (tap twice to run) | Choose |
| ✕ | Attack | Select / Change |
| ○ | Jump | Back |
| □ | Defend | |
| START | Pause | |
| SELECT | Fast-forward (hold) | |

Attack, Jump and Defend can be moved to other buttons on the Controls page. Special moves
are short sequences such as □ → forward → ✕; every fighter has their own.

## Build from source

The Vita build runs in Docker with VitaSDK:

```sh
./dist/build-vita.sh
```

The package is written to `build/vita/native/openlf2.vpk`. See [BUILDING.md](BUILDING.md)
for the other platforms. To preview the Vita front end on a desktop build, start it with
`OPENLF2_VITA_UI=1` in the environment.

The bubble is the OpenLF2 icon. The LiveArea background and gate are original artwork drawn
from `dist/vita/livearea/*.svg`, which `tools/icons/make_icons.py` renders into the VPK.

## Relationship to OpenLF2

This project follows [OpenLF2](https://github.com/OpenLF2/OpenLF2) and pulls in its updates;
everything in the game itself, modding, translations and network play comes from there.
Fixes that help every platform are offered back to OpenLF2. Please report problems with the
Vita Edition [here](https://github.com/danielv27/OpenLF2-Vita-Edition/issues), not to
OpenLF2.

Thanks to the OpenLF2 contributors for the engine this edition is built on.

## License

OpenLF2 Vita Edition, like OpenLF2, is MIT-licensed ([LICENSE](LICENSE)). This license
does not cover the original game, its executable, or its assets.

## The original game

Little Fighter 2 was created by Marti Wong and Starsky Wong. Visit the
[original Little Fighter 2 website](https://www.lf2.net/en/intro.html). Support them with the
[Little Fighter 2 Remastered by Marti Wong](https://www.lf2.net/) or on its
[Steam page](https://store.steampowered.com/app/3249650/).

## Trademarks

Little Fighter 2, Nintendo Switch, PlayStation Vita, PlayStation 5, Windows, Android, macOS, and iOS
are names or marks of their respective rights holders. They are used here only to identify
the game or platforms. OpenLF2 and OpenLF2 Vita Edition are independent projects and are
not affiliated with or endorsed by those rights holders.
