<p align="center">
  <img src="icon.jpg" width="96" alt="Dungeon Rampage Haxe" />
</p>
<h1 align="center">Dungeon Rampage Haxe</h1>

<p align="center">
A smoother native port of Dungeon Rampage for Windows, Linux, and macOS,
with modding support.
</p>

## Install and play

The recommended way to play DRH is
[DRH Launcher](https://github.com/Tutez64/DRH-Launcher), which handles DRH installation,
updates, and launch for you.

DRH Launcher also provides additional features such as mods, launch option presets,
custom launch arguments, session history with logs and playtime, release history,
and more.

Download it from [drhlauncher.com](https://drhlauncher.com), which also has the
installation instructions, the list of mods and the modding docs.

You need to own the official
[Dungeon Rampage](https://store.steampowered.com/app/3053950/Dungeon_Rampage/)
on Steam and keep Steam open while playing. Otherwise, DRH cannot connect to the official servers.

## Why use DRH?

The official game can run poorly and suffer from input delay issues.
DRH is a native build: it usually provides much better performance,
avoids the input delay issue and supports mods.

Like in the official game, restarting occasionally is recommended as performance degrades over time.

## Mods

DRH runs mods. Install them from the **Mods** page of
[DRH Launcher](https://github.com/Tutez64/DRH-Launcher): it lists the mods of the
[DRH Mods Index](https://github.com/Tutez64/DRH-Mods-Index), each reviewed before it
is listed, installs what they need, and keeps them updated.

To make one, start with [Making a mod](docs/making-a-mod.md); share ideas and ask
questions on the [Discord server](https://discord.gg/VvWbNspZrQ). The design is in
[docs/modding.md](docs/modding.md).

## Community

Join the [Discord server](https://discord.gg/VvWbNspZrQ) to discuss DRH and DRH Launcher,
get update notifications, and see occasional previews.

## Technical overview

DRH is a port of Dungeon Rampage from AS3/AIR
(see [Dungeon Rampage Decompiled](https://github.com/Tutez64/Dungeon-Rampage-Decompiled)) to Haxe.
It uses [OpenFL](https://www.openfl.org/), a graphical library that reimplements Flash/AIR APIs
with native targets and modern tooling.

This project required months of work, most of it in the following open-source projects:

- [JPEXS](https://github.com/Tutez64/jpexs-decompiler/tree/dev), the decompiler (see [Dungeon Rampage Decompiled](https://github.com/Tutez64/Dungeon-Rampage-Decompiled)).
- [ax4](https://github.com/Tutez64/ax4), my AS3 to Haxe converter based on ax3.
- [OpenFL](https://github.com/Tutez64/openfl), [SWF](https://github.com/Tutez64/swf), [Lime](https://github.com/Tutez64/lime), and [libhxcpp](https://github.com/Tutez64/libhxcpp), which continues hxcpp.
- [SteamWrap](https://github.com/Tutez64/SteamWrap), used to replace the Steam ANE.
- [hxScript](https://github.com/Tutez64/hxscript), the in-process Haxe/cppia runtime for mods.
- [air-compat](https://github.com/Tutez64/air-compat), AIR's newer `air.*` APIs for OpenFL, such as the WebSocket the game connects with.

## Build from source

The project depends on forked versions of OpenFL, Lime, SWF, libhxcpp, SteamWrap, hxScript, and wsproto,
and on air-compat and ax4, which are included as Git submodules.
The release workflow, [`.github/workflows/package-drh.yml`](.github/workflows/package-drh.yml),
runs every step below on each system.

### Requirements

- [Haxe](https://haxe.org/) 4.3.7, the version releases are built with
- A C++ toolchain supported by hxcpp
  - Windows: install the [Build Tools for Visual Studio](https://visualstudio.microsoft.com/downloads) (tick `Desktop development with C++`)
- The [Steamworks SDK](https://partner.steamgames.com/doc/sdk), for SteamWrap
  (the release workflow takes it from [rlabrecque/SteamworksSDK](https://github.com/rlabrecque/SteamworksSDK))

Install the regular haxelib dependencies:

```bash
haxelib install format
haxelib install hxp
```

### Clone the repository

```bash
git clone --recurse-submodules https://github.com/Tutez64/Dungeon-Rampage-Haxe
cd Dungeon-Rampage-Haxe
```

If you cloned without `--recurse-submodules`, initialize the submodules afterwards:

```bash
git submodule update --init --recursive
```

### Register the submodules with haxelib

The build resolves these libraries through haxelib. `haxelib dev` is required, and it
is global: two checkouts share one link. Run the commands from the repository root:

```bash
haxelib dev lime submodules/lime
haxelib dev openfl submodules/openfl
haxelib dev swf submodules/swf
haxelib dev steamwrap submodules/SteamWrap
haxelib dev libhxcpp submodules/libhxcpp
haxelib dev hxcpp submodules/libhxcpp
haxelib dev hxscript submodules/hxscript
haxelib dev air-compat submodules/air-compat
```

libhxcpp is registered under its own name and as `hxcpp`, as its setup does.

Lime depends on libraries of its own. Install the versions its `haxelib.json` names, and
CrossByte, which Lime's command-line tools are built with:

```bash
haxelib install submodules/lime/haxelib.json
haxelib install crossbyte 1.0.1
```

### Rebuild helper tools

```bash
haxelib run lime rebuild cpp -debug # add -64 on Linux, which otherwise builds 32-bit too
haxelib run lime rebuild tools
haxelib run lime rebuild hxcpp
haxelib run lime rebuild swf
```

Then Lime's native library, for your system:

```bash
haxelib run lime rebuild linux -64 # Windows: windows -64; macOS: mac
```

SteamWrap: `setup` asks for the Steamworks SDK's folder and for hxcpp's, which is
`submodules/libhxcpp` (give full paths), and copies their files into `native/`.

```bash
cd submodules/SteamWrap
./setup.sh # .bat on Windows
./build # .bat on Windows
cd ../..
```

`build` also tries a 32-bit build (and an ARM one on Linux and macOS), which can fail on your
system: only the 64-bit one (ARM on Apple Silicon) is needed.

### Build the game

Lime reads `generated_swf_libraries.xml` when it parses `project.xml`, so
regenerate it before a `cpp` build (it lists `Resources/**/*.swf` plus the
preload/generate rules in `edits/swf_libraries/`).

The first native (`cpp`) build exports SWF fonts with
[JPEXS FFDec](https://github.com/Tutez64/jpexs-decompiler/tree/dev) (Java 8+).
Set `FFDEC_HOME`, put `ffdec` on `PATH`, or keep `jpexs-decompiler` next to this
repo. Later builds reuse `bin/obj/ffdec_fonts/`.

From the repository root:

```bash
haxe edits/swf_libraries/generate.hxml
haxelib run openfl build project.xml cpp
```

For a debug build, append `-debug`.

Replace `build` with `test` if you want the game to launch automatically after compiling.

Since V16, as in the official game, the frame rate is set in the game's options (**Display**, **FPS**).
Its default is the main screen's refresh rate, or 120 FPS when that is unknown.
Earlier native builds accept `--fps auto` or `--fps <value>` instead, which
[DRH Launcher](https://github.com/Tutez64/DRH-Launcher) sets for them.

## Contributing

Issues and pull requests are welcome. Many fixes belong in a separate project rather than
in this repository: one of the submodules, or the decompiler, since a bug can come from
a wrong decompilation. When that project is a fork:

1. Open a pull request to the upstream project:
   [OpenFL](https://github.com/openfl/openfl), [Lime](https://github.com/openfl/lime),
   [SWF](https://github.com/openfl/swf), [libhxcpp](https://github.com/openfl/libhxcpp),
   [hxScript](https://github.com/MeguminBOT/hxscript),
   [wsproto](https://github.com/DimensionscapeOrg/wsproto), or
   [JPEXS](https://github.com/jindrapetrik/jpexs-decompiler). Everyone gets the fix,
   and the fork has one less patch to carry.
2. Open a pull request with the same commit to the fork (`Tutez64/<project>`), with a
   link to the upstream one. DRH uses the forks, so the fix reaches DRH without
   waiting for upstream.

A fix to code that exists only in the fork goes to the fork alone, as does any fix to
SteamWrap, whose upstream is no longer maintained. Projects that are not forks, such
as ax4 and air-compat, take pull requests directly.

## License and disclaimer

Dungeon Rampage Haxe is an unofficial, fan-made project and is not affiliated
with, endorsed by, sponsored by, or authorized by the developers, publishers,
or other rights holders of Dungeon Rampage.

Dungeon Rampage and all original game code, assets, artwork, audio, characters,
trademarks, and other intellectual property belong to their respective rights
holders.

The GNU General Public License v3.0 or later included in this repository applies only to
original code and modifications created by Dungeon Rampage Haxe contributors,
to the extent that they hold the necessary rights. It does not grant any rights
to material originating from Dungeon Rampage or from other third parties.
Third-party components remain governed by their respective licenses.
