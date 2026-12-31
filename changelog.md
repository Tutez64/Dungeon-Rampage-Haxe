Working changelog for the next release. Update it as work lands.
The release workflow puts these sections, as the tag has them, in the GitHub release notes under `Changelog`, a preview's too; empty sections and bullets are left out. Edit a release's draft there to change them.


### Added

- Discord: your profile shows that you play DRH: in town, or your dungeon, its floor and how many play it. `Discord status`, in the interface settings, turns it off.
- Loading screen: a button to the website, drhlauncher.com.

### Improved

Up to 25% more FPS in a fight, depending on the effects on screen. Thanks to @Drandoxy for all of it:

- Glows and colour effects on heroes, monsters and projectiles are redrawn only when they change (#59).
- Which props are out of view is checked less often (#60).
- Objects with no cached bitmap skip its update, and containers with nothing to draw are left out of the render until they change (Tutez64/openfl#3, Tutez64/openfl#4).

### Fixed

- Controllers: plugging one in or unplugging it no longer freezes the game on Windows (#61). Thanks to @MasterAlexS for the report.
- Dungeons: a short chat message from a teammate whose name has characters such as 𝔎 or 😀 no longer makes the HUD disappear until a restart, nor breaks the end screen.
- Dungeons: a growth effect cut short, or a floor that ends during a teleport attack, no longer causes an error.
- Settings: in a dungeon, a click in the menu, such as on the MODS tab's search line, no longer moves the hero.
- Mods: in a dungeon, a mod's button over a HUD button gets its clicks. Thanks to @Ricardo-Bertolotti for the cause and the fix.
- Mods: a button made from the settings button's art no longer turns opaque in dungeons and back in town.
- Mods: `onStateExit` also tells of the town's screen that closes when the town is left. Thanks to @Drandoxy for finding it.
- Mods: a mod that writes another mod's static through `Type.resolveClass` reaches it (hxScript #91). Thanks to @Ricardo-Bertolotti for finding it.

### Internal

- hxScript: upstream `main` with our open pull requests on top, #91 added.
- Lime: SDL's gamepads are left off (openfl/lime#2834), so OpenFL's `GameInput` finds no controller. A mod reads them through the game's Steam Input.
