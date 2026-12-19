Working changelog for the next release. Update it as work lands.
The release workflow puts these sections, as the tag has them, in the GitHub release notes under `Changelog`, a preview's too; empty sections and bullets are left out. Edit a release's draft there to change them.


### Added

- 

### Improved

- 

### Fixed

- Mods: in a dungeon, a mod's button drawn over a button of the HUD gets its clicks, which the HUD took. Thanks to RB7 for finding the cause and the fix.
- Mods: a mod that writes another mod's static through `Type.resolveClass` reaches it (hxScript #91). Thanks to RB7 for finding it.

### Internal

- hxScript: upstream `main` with our open pull requests on top, #91 added.
