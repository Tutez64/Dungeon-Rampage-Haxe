Working changelog for the next release. Update it as work lands.
The release workflow puts these sections, as the tag has them, in the GitHub release notes under `Changelog`, a preview's too; empty sections and bullets are left out. Edit a release's draft there to change them.


### Added

- Discord: your profile shows that you play DRH: in town, or your dungeon, its floor and how many play it. `Discord status`, in the interface settings, turns it off.

### Improved

- Dungeons: glows and colour effects on heroes, monsters and projectiles are redrawn only when they change, for about 7% more FPS in a fight (#59). Thanks to @Drandoxy.
- Dungeons: which props are out of view is checked less often, for a little less work each frame (#60). Thanks to @Drandoxy.
- Interface: objects with no cached bitmap skip its update, and containers with nothing to draw are left out of the render until they change, for a little less work each frame (Tutez64/openfl#3, Tutez64/openfl#4). Thanks to @Drandoxy.
- Loading screen: a button to the website, drhlauncher.com, beside a smaller one for Discord.

### Fixed

- Mods: in a dungeon, a mod's button over a HUD button gets its clicks. Thanks to @Ricardo-Bertolotti for the cause and the fix.
- Mods: a mod that writes another mod's static through `Type.resolveClass` reaches it (hxScript #91). Thanks to @Ricardo-Bertolotti for finding it.
- Settings: in a dungeon, a click in the menu, such as on the MODS tab's search line or headers, no longer moves the hero.
- Dungeons: a teammate whose name has characters such as 𝔎 or 😀 no longer makes the HUD disappear until a restart, and the end screen break, after a short chat message.
- Mods: a button made from the settings button's art no longer turns opaque in dungeons and back in town.
- Mods: `onStateExit` also tells of the town's screen that closes when the town is left. Thanks to @Drandoxy for finding it.
- Controllers: plugging one in or unplugging it no longer freezes the game on Windows (#61). Thanks to @MasterAlexS for the report.
- Dungeons: a growth effect cut short, or a floor that ends during a teleport attack, no longer causes an error.

### Internal

- hxScript: upstream `main` with our open pull requests on top, #91 added.
