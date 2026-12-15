Working changelog for the next release. Update it as work lands.
The release workflow puts these sections, as the tag has them, in the GitHub release notes under `Changelog`, a preview's too; empty sections and bullets are left out. Edit a release's draft there to change them.


### Added

- Mods: the MODS tab of the settings has a search line, and a header per mod to fold its options or mark it as a favorite. Favorites come first, and they are kept between sessions, as are the mods left open. Thanks to MasterAlexS for the idea of the search, and to RB7 for that of the favorites.

### Improved

- Mods: the game starts several seconds faster with many mods. Compiling 29 of them takes under half a second, where it took about 6.

### Fixed

- Dungeons: the game could freeze for good on some collisions, because of a bug in the original game's physics library.
- Mods: a mod could close the game by passing a text for an optional argument, as Chest Hunter did when a run stopped on a wanted weapon.
- Mods: a mod that reads a static property such as `openfl.Lib.current`, or has a `using` of one of its own classes, no longer fails.
- Mods: a mod the game cannot compile now runs its `init`, though it stays slower and can still fail.
- Town: the background of the BATTLE! sign no longer shows past its letters. Thanks to Infezione for the fix (openfl/openfl#2975).

### Internal

- Errors: the log says where an uncaught error was thrown. `tools/debug/symbolize.py` turns those addresses into function names.
- Releases: DRH Launcher can check for updates without GitHub's API, whose hourly limit blocked players on a shared address. Previews (`V<N>-preview.<K>`) are offered to the players who turned them on.
- Libraries: libhxcpp and hxScript follow their upstream `main`, with our open pull requests on top.
- Mods: the environment variable `DRH_MODS_INTERPRETED` leaves the mods it names interpreted, to test them that way.
