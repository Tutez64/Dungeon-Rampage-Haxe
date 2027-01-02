# Making a mod

The steps to make, test and publish a mod for DRH. Each one is a DRH Launcher command ([Mod repository](modding.md#mod-repository) says what each does); the rules are in the [modding document](modding.md), linked here instead of repeated.

- What a mod can read, listen to and draw: the [`api` reference](https://github.com/Tutez64/DRH-Mod-API/blob/master/docs/api.md).
- Examples: [Party Board](https://github.com/Tutez64/DRH-Mod-Party-Board) only uses the `api`; [Inspector](https://github.com/Tutez64/DRH-Mod-Inspector) reaches the game's own classes, and shows them as they run.
- Questions, and what the `api` should offer next: the [Discord server](https://discord.gg/VvWbNspZrQ).

## Commands

They run in a terminal, from the launcher's executable (DRH Launcher 0.6.0 or later). Below, `DRH-Launcher` stands for its path:

| System | Path |
| --- | --- |
| Windows | `"%LOCALAPPDATA%\DRH Launcher\bin\DRH-Launcher"`; in PowerShell, `& "$env:LOCALAPPDATA\DRH Launcher\bin\DRH-Launcher"` |
| Linux | `~/Applications/DRH-Launcher.AppImage` |
| macOS | `"/Applications/DRH Launcher.app/Contents/MacOS/DRH-Launcher"` |

They need git. Publishing needs a GitHub account.

## Create

1. `DRH-Launcher --new-mod <folder>` asks for the mod's `name` and your `author` name, takes the `id` the name gives (`Cool Mod` gives `cool_mod`; it is the mod's folder and package, and asked for when the name gives none: [rules](modding.md#modjson)), then makes the folder from [DRH-Mods-Template](https://github.com/Tutez64/DRH-Mods-Template), with its first commit.
2. It opens GitHub's page to create the repository: keep it public and named `DRH-Mod-<Name>` as it suggests (the index takes no other name), then push with the two lines it prints.
3. Fill `description` in `mod.json`, and `README.md`: its first line is what GitHub visitors read first, replace it with what the repository is; its shown zone is what the launcher shows on the mod's page ([markers](modding.md#mod-repository)). `DRH-Launcher --check-mod <folder>` says what is left.

Four things no command checks, which the index's reviewer does ([Mod repository](modding.md#mod-repository), [Policy](modding.md#policy)):

- **License.** Keep the template's GPLv3 or pick another GPL-compatible one.
- **The game's art.** `Resources/` is for your own files. An icon or a picture that is in the game is loaded from the game when the mod runs, with `context.art`, never copied into the mod.
- **A mod made from another.** If yours starts from a mod of the index, its shown zone says which one, and whether yours replaces it, so that a player does not enable both.
- **Playing by itself.** A mod that plays in the player's place (attacks, moves or uses power-ups by itself, for example) does it only when the player is alone or with friends (`Player.isFriend`), and stops while anyone else is in the dungeon.

## Write

The entry is `src/Main.hx`, a `mods.api.Mod`. Each file under `src/` is in `mods.<id>` or the sub-package of its folder ([package rule](modding.md#modjson)). The [`api` reference](https://github.com/Tutez64/DRH-Mod-API/blob/master/docs/api.md) lists what the mod gets: its lifecycle, the game's events and live state, the overlay to draw on, and its folders, `Resources/` to read and `data` to write.

A mod that only uses the `api` keeps working across DRH updates. Reaching the game itself, its classes through `context.core`, its pictures with `context.art` or its dictionaries with `Dictionaries`, makes it `extends`: add `"uses": ["extends"]` and `drh`, the DRH tags it was tested on, to `mod.json` ([Mod kinds](modding.md#mod-kinds)). The launcher warns its players that a DRH update may break it. Inspector shows how, and what there is to reach.

An option, in the game's MODS tab, changes how the mod behaves. Turning the whole mod off is the launcher's, and showing or hiding what it draws during play is a key action, in CONTROLS: neither needs a row in the settings. A panel of the mod's own is not for its options: it is for what is set while seeing the result, such as a position, a size or a look, and the row or key action that opens it names what it sets.

What the mod keeps from one run to the next goes through `context.save` and `context.load`: a file it writes over by itself can be lost when the game stops meanwhile. Options and key actions are kept without it.

A mod with a window to open from the town or a dungeon puts its button under the game's settings one with `context.menuButton`, rather than at a place of its own, where another mod's may be. The player chooses where it shows, so the mod has no option for that.

## Performance

What a mod runs on every frame, in an `ENTER_FRAME` handler or a timer as frequent, is added to every frame of every player who has it. That is where a mod's cost is: one that goes through every actor on each frame can cost more than all the other mods together.

- A field of a game or OpenFL object, read or written from a mod, is looked up by name, tens of nanoseconds each time, where the game's own code reads memory: `npc.gmNpc.Constant` is two lookups. Read it once into a local, and keep what does not change, such as an actor's name or its table row, with the object the mod makes for it.
- A field of one of the mod's own classes costs as much, unless the variable is declared with its class: `var entry:Entry = entries.get(id)` then reads it directly, about twenty times faster. A loop variable and what a map answers have no type until one is written.
- React rather than look: the `api`'s events and the core's ([Game events](modding.md#game-events)) say when an object arrives, leaves or receives a field. What has to be looked at can be looked at a few times a second.
- The `api`'s lists (`state.heroes`, `floor.monsters`, `floor.tiles`) and the game's `toArray()` are copies made at each read: take them when something changed, not on each frame.
- Change what is shown when its value changed: a position, a text or a layout worked out again on each frame for the same result is the same cost each time.

## Test

`DRH-Launcher --run-mod <folder>` installs what the mod needs from the index, the `api` included, and starts DRH with it. It prints the game's output, where `context.log` lines read `mod <id>: …`, then, once you quit, each mod's outcome ([Last-run report](modding.md#last-run-report)). The sources are read at each start: edit, quit, run again.

It runs the latest `api` of the major `mod.json` names. `api` is the version the mod is tested with ([rules](modding.md#modjson)): `--new-mod` writes the latest one; raise it when the mod starts using something a later `api` added.

## Publish

1. Raise `version` in `mod.json` ([rules](modding.md#modjson)) and commit. Tag that commit `v<version>` and push the tag (`git tag v0.1.0`, `git push origin v0.1.0`): the release workflow drafts a GitHub release with the mod's zip and its index entry.
2. Test that zip, `DRH-Launcher --run-mod <zip>`, then publish the release on GitHub.
3. `DRH-Launcher --submit-mod <folder>` checks the release as the index will, then proposes it. The first time, it opens the index's fork page: fork it, then run it again. It opens the pull request's page: create it (with `--gh`, it opens no page and prints the `gh` command that creates it from a terminal). If you redo the release or publish a new version before it is merged, run it again: it updates the pull request. When a review asked for changes, click **Re-request review** on the pull request once they are in, for the reviewer to know. The index CI checks it, and a reviewer reads its diff against your previous version ([Index entry](modding.md#index-entry)).
