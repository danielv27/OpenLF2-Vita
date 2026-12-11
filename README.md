<p align="center"><img src="dist/io.github.openlf2.OpenLF2.svg" alt="OpenLF2 logo" width="128" height="128"></p>

# OpenLF2 Vita Edition

[![Release](https://img.shields.io/github/v/release/danielv27/OpenLF2-Vita-Edition)](https://github.com/danielv27/OpenLF2-Vita-Edition/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/danielv27/OpenLF2-Vita-Edition/total)](https://github.com/danielv27/OpenLF2-Vita-Edition/releases)
[![Platform: PS Vita](https://img.shields.io/badge/platform-PS%20Vita-003791?logo=playstation&logoColor=white)](#install)
[![Based on OpenLF2](https://img.shields.io/badge/based%20on-OpenLF2-e05d44)](https://github.com/OpenLF2/OpenLF2)
[![License: MIT](https://img.shields.io/github/license/danielv27/OpenLF2-Vita-Edition)](LICENSE)

Little Fighter 2 on your PS Vita, with menus, button prompts and a screen layout made for
the handheld.

It's built on [OpenLF2](https://github.com/OpenLF2/OpenLF2), an open-source remake of
Little Fighter 2 v2.0a, the classic by Marti Wong and Starsky Wong. OpenLF2 already runs
on the Vita, but with the menus from the PC version. This edition gives it a proper Vita
front end and fixes the problems that came up along the way.

<p align="center"><img src="docs/screenshots/vita-fight.jpg" alt="A widescreen fight in the Demo mode, with each fighter's face, HP and MP at the top" width="960"></p>

<p align="center">
  <img src="docs/screenshots/vita-home.jpg" alt="The home screen: VS Mode, Stage Mode, championships, Battle Mode, Demo, Controls and Options" width="49%">
  <img src="docs/screenshots/vita-controls.jpg" alt="The Controls page with the Vita's buttons and the special-move inputs" width="49%">
</p>

## Install

You need a Vita that can run homebrew, and
[VitaShell](https://github.com/TheOfficialFloW/VitaShell/releases).

1. Download `openlf2.vpk` from the
   [Releases page](https://github.com/danielv27/OpenLF2-Vita-Edition/releases).
2. Copy it to your Vita and install it with VitaShell.
3. Start the game. The first time, it needs the original **Little Fighter 2 v2.0a
   installer**, which holds the characters, stages and sounds. The game offers to download
   it over Wi-Fi. You can also copy `LF2_v2.0a.exe` or `lf2_v20a_Setup.exe` to
   `ux0:data/OpenLF2/` yourself.

None of the original game comes with this download. The game reads what it needs straight
from the installer, so nothing else gets installed or unpacked. If you already have
OpenLF2's own Vita build, this one replaces it and keeps your settings.

Something not working? [Open an issue](https://github.com/danielv27/OpenLF2-Vita-Edition/issues),
and attach `ux0:data/OpenLF2/openlf2.log` if you can.

## Building it yourself

You need Docker. Then run:

```sh
./dist/build-vita.sh
```

The VPK ends up in `build/vita/native/openlf2.vpk`. [BUILDING.md](BUILDING.md) covers the
other platforms. To try the Vita menus on a computer, start a desktop build with
`OPENLF2_VITA_UI=1` set.

The LiveArea background and start gate are drawn in `dist/vita/livearea/*.svg` and turned
into pictures during the build.

## Built on OpenLF2

How the game plays, along with mods and translations, all comes from
[OpenLF2](https://github.com/OpenLF2/OpenLF2), and this edition keeps pulling in its
updates. OpenLF2 also has network play, but the Vita menus don't offer it yet. Thanks to
everyone who works on OpenLF2.

Please report Vita Edition problems [here](https://github.com/danielv27/OpenLF2-Vita-Edition/issues)
rather than to OpenLF2.
