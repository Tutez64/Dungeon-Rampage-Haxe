Working changelog for the next release. Update it as work lands.
At tag time, copy these sections into the GitHub release notes under `Changelog`.


### Fixed

- Steam Deck: the game asks Steam whether it runs on one, as DR does, where it always took the answer for no: it shows the controller's prompts from the start and hides the mouse cursor.
- macOS: the loading screen's lines and its Discord button show every letter, where only the capitals showed.
- Texts: letters are spaced as their font gives it, as in DR, where each letter's width was rounded to a whole pixel before the text was scaled, up to 1.5 pixels off on a HUD label (#3).
- Mods: a mod that names bare, without an import, a type another package declares or imports runs compiled again, as before V18, where it was left interpreted and failed with `Unknown identifier`.

### Improved

- Mods: a mod's button in the settings is the game's own action row, as Controller bindings is, where it was the row of a key with half its parts hidden. It can have a description, with the API 1.7.
- Linux: the game takes about 115 MB less on disk, and its download is 25 MB smaller: the executable and its two native libraries no longer carry the names of their functions.

### Internal

- CI: a build compiles the files a change touches, where every build compiled all 5,500 of them: the objects are kept in hxcpp's compile cache, which finds one by what it was compiled from. On the same commit a build takes 11 minutes on Linux, 13 on Windows and 26 on macOS, where it took 1 h 18, 1 h 51 and 2 h 34.
- Releases: each platform's function names are kept in a file of the release (`Linux.symbols.tar.xz`, `Windows.symbols.zip`, `macOS.symbols.tar.xz`): `.debug` files that gdb and perf read next to the binaries, a PDB, and a dSYM per architecture. A native crash on Windows could not be traced to a function before.
- Libraries: Lime 8.4.0 (its develop), libhxcpp 6.0.4 and hxScript 2.1.0, with OpenFL, swf and SteamWrap to match. The forks carry only the pull requests still open: what upstream merged, or did another way, is upstream's code now.
- Builds: a cold build processes the 95 SWF libraries in 84 s and 1.2 GB of memory, where our fork of Lime took 144 s and 2.7 GB, running one process per library, 16 at a time. Lime now runs one process for all of them, as upstream does, which took 385 s and 4 GB with the swf tool as it was: it kept every library it had read alive, a ByteArray growing on Neko zeroed a byte at a time memory Neko had already zeroed, the CRC32s and a shape's commands were computed at Neko's slowest, and a library could take the scaling grid of another. The libraries written are the same as before.
- Network: the game reaches its server through `air.net.WebSocket` from air-compat, a library of AIR's APIs past 32 over Lime's WebSocket, checked against AIR itself, where our fork of OpenFL carried a WebSocket of its own. Lime's native WebSockets sent an Origin header the server refuses (403): wsproto comes from a submodule without it until the fix is released.
- libhxcpp: a `Bool` argument with a default of `true`, left out of a call, could arrive as whatever the stack held: hxcpp left the value of an absent argument unset, and GCC could read it as the result. Found through air-compat's `ZipEntry`; our fork carries the fix until upstream takes it.
- Linux: SteamWrap's build puts `libsteam_api.so` beside `steamwrap.ndll`, and Lime copies it beside the game from there, where it needed architecture defines that Lime declined.
