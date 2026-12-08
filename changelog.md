Working changelog for the next release. Update it as work lands.
At tag time, copy these sections into the GitHub release notes under `Changelog`.


### Fixed

- Mods: a mod that reads or writes a static property of the game or of OpenFL, such as `openfl.Lib.current` or `flash.Lib.current`, is compiled. That module was refused and left interpreted, where a mod extending `mods.api.Mod` then failed with `Unknown identifier: Hub`, a name it never wrote (hxScript #81).
- Mods: the game no longer closes at loading with a mod that reads an array of objects a function returned, such as Benchmark's compact panel. libhxcpp now reads such an array's elements in place, and the array was not built as one; hxScript converts it first (hxScript #82 and #83).

### Improved

- Mods: the MODS tab of the settings has a search line, which matches a mod's name or an option's label, and a header per mod that folds its options and marks it as a favorite; a button opens or folds them all. Favorites come first, the other mods by name, and the mods left open and the favorites are kept from one session to the next. Thanks to MasterAlexS for the idea of the search, and to RB7 for that of the favorites.

### Internal

- Mods: the game calls the host for its settings and its loading screen through commits of the edits stack, like its other calls, where a build macro added them without a trace in `src/`. `modding.Hooks` keeps the rules over a family of classes: game objects' `destroy()` and the network components' field names.
- Conversion: `refresh import` names its commit after the pair, `Refresh src from edits/<pair>`, where it wrote `edits/latest`.
- Errors: an uncaught error's log line ends with where it was thrown, as `Called from Dungeon Rampage Haxe.exe.0x14000cd59` lines: release builds kept no stack, so a `Null Object Reference` said nothing of its place. `tools/debug/symbolize.py <log> <folder>` names those functions with the release's published symbols. An uncaught error event is written whole, with its class and type, where its text alone could be empty.
- libhxcpp: follows its upstream `main` again, 100 commits later, with two PRs merged on top: `HXCPP_NATIVE_EXCEPTION_STACK`, and the fix of a comparison GCC warned of once per typed call signature, 845,000 times a build, which made the build's log 685 MB.
- hxScript: follows its upstream `main` (the NME and ceramic presets), with the open pull requests on top as before and #81.
