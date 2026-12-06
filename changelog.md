Working changelog for the next release. Update it as work lands.
At tag time, copy these sections into the GitHub release notes under `Changelog`.


### Fixed

- 

### Improved

- Mods: the MODS tab of the settings has a search line, which matches a mod's name or an option's label, and a header per mod that folds its options and marks it as a favorite; a button opens or folds them all. Favorites come first, the other mods by name, and the mods left open and the favorites are kept from one session to the next. Thanks to MasterAlexS for the idea of the search, and to RB7 for that of the favorites.

### Internal

- Mods: the game calls the host for its settings and its loading screen through commits of the edits stack, like its other calls, where a build macro added them without a trace in `src/`. `modding.Hooks` keeps the rules over a family of classes: game objects' `destroy()` and the network components' field names.
- Conversion: `refresh import` names its commit after the pair, `Refresh src from edits/<pair>`, where it wrote `edits/latest`.
