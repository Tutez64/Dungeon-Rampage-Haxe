Working changelog for the next release. Update it as work lands.
The release workflow puts these sections, as the tag has them, in the GitHub release notes under `Changelog`, a preview's too; empty sections and bullets are left out. Edit a release's draft there to change them.


### Fixed

- Mods: a mod that reads or writes a static property of the game or of OpenFL, such as `openfl.Lib.current` or `flash.Lib.current`, is compiled. That module was refused and left interpreted, where a mod extending `mods.api.Mod` then failed with `Unknown identifier: Hub`, a name it never wrote (hxScript #81).
- Mods: a mod the game could not compile, left interpreted, loads and runs its `init`, where it failed before running any code of its own, with `Unknown identifier: Hub`. A method a mod inherits from `mods.api.Mod` ran with the mod's imports, not the API's, which names `Hub` in it (hxScript #86), and called the API's own empty `init` rather than the mod's (hxScript #88). Interpreted stays slower and often broken: left interpreted on purpose, the thirty mods of a test set all failed at load, where three now do and most of the others still do little.
- Mods: a mod's `using` of one of its own classes works whatever ran before it. It was dropped without an error when nothing of the mods had run yet, and the calls through it failed with `has no field` (hxScript #87).
- Mods: a mod no longer closes the game when one of its methods passes a text to another of its methods for an optional argument. Chest Hunter did when a run stopped on a wanted weapon (hxScript #84).
- Dungeons: the game could freeze for good when the physics stepped two bodies whose collision fell just short of the end of the frame. The original game's physics library looped forever on it, which Flash Player probably cut short after 15 seconds.
- Town: the yellow and orange background of the BATTLE! sign no longer shows past its letters, which it did until the mouse first went over the door (lately, for a moment). OpenFL drew a glowing element with a masked part without its mask on one redraw in two. Thanks to Infezione for the fix (openfl/openfl#2975).

### Improved

- Mods: the game starts several seconds faster with many mods: compiling 29 mods took about 6 seconds, which grew faster than their number, and now takes under half a second (hxScript #85).
- Mods: the MODS tab of the settings has a search line, which matches a mod's name or an option's label, and a header per mod that folds its options and marks it as a favorite; a button opens or folds them all. Favorites come first, the other mods by name, and the mods left open and the favorites are kept from one session to the next. Thanks to MasterAlexS for the idea of the search, and to RB7 for that of the favorites.

### Internal

- Mods: the game calls the host for its settings and its loading screen through commits of the edits stack, like its other calls, where a build macro added them without a trace in `src/`. `modding.Hooks` keeps the rules over a family of classes: game objects' `destroy()` and the network components' field names.
- Conversion: `refresh import` names its commit after the pair, `Refresh src from edits/<pair>`, where it wrote `edits/latest`.
- Errors: an uncaught error's log line ends with where it was thrown, as `Called from Dungeon Rampage Haxe.exe.0x14000cd59` lines: release builds kept no stack, so a `Null Object Reference` said nothing of its place. `tools/debug/symbolize.py <log> <folder>` names those functions with the release's published symbols. An uncaught error event is written whole, with its class and type, where its text alone could be empty.
- libhxcpp: follows its upstream `main` again, 100 commits later, with two PRs merged on top: `HXCPP_NATIVE_EXCEPTION_STACK`, and a fix for a `-Wenum-compare` warning GCC gave once per typed call signature.
- hxScript: follows its upstream `main` (the NME and ceramic presets), with the open pull requests on top, #81 to #88 among them.
- Releases: a release also carries its manifest as `manifest.json`, which DRH Launcher downloads from the latest release without GitHub's API. Players on an internet address many share (a mobile connection, a VPN, a school) found the API's 60 requests an hour without an account used up, and the launcher could not check for updates ("403 rate limit exceeded"). V20 got the file too.
- Releases: a tag `V<N>-preview.<K>` makes a preview, a pre-release published at once, which DRH Launcher offers to the players who turned previews on; other tags still make a draft, published by hand. A preview's notes say what it is.
- Releases: the notes take the sections of `changelog.md` as the tag has them, empty ones left out, where they were copied by hand.
- Releases: a tag push starts the release of that tag on master, which builds it there. GitHub lets a run read the caches of its own tag and of master only: built on its tag, a release started from the compile cache master last saved, and saved one no later release could read, so after a compiler update each release compiled the whole game again (an hour on Linux) until a test build on master.
- Mods: `DRH_MODS_INTERPRETED=<id>,<id>`, or `*` for every mod, leaves those mods interpreted and compiles the others, to see how a mod fares when the compiler cannot take it.
