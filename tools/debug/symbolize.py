#!/usr/bin/env python3
"""Names the native frames of a game log's uncaught errors.

Built with HXCPP_NATIVE_EXCEPTION_STACK, DRH writes the stack of an uncaught
error as lines such as

    Called from Dungeon Rampage Haxe.exe.0x14000cd59

the module, then the address in its file. This prints the log again with the
function after each frame it can name, from the release's symbols:

    tools/debug/symbolize.py game.log symbols/

symbols/ holds what the release published for the log's platform, with each
module under its own name:
- Windows: "Dungeon Rampage Haxe.exe" from the game's zip, beside
  DungeonRampageHaxe.pdb from the symbols zip (llvm-symbolizer needs both);
- Linux: the "<module>.debug" files of the symbols archive;
- macOS: the "Dungeon Rampage Haxe-<arch>.dSYM" folders, with --arch.

The release must be the log's own: its "Version:" line says which. Needs
llvm-symbolizer (LLVM), as llvm-symbolizer or llvm-symbolizer-<version>.
"""

import argparse
import glob
import json
import os
import re
import shutil
import subprocess
import sys

FRAME = re.compile(r"Called from (?P<module>.+?)\.(?P<address>0x[0-9a-fA-F]+)\s*$")


def find_symbolizer():
    found = shutil.which("llvm-symbolizer")
    if found:
        return found
    versioned = []
    for folder in os.environ.get("PATH", "").split(os.pathsep):
        for path in glob.glob(os.path.join(folder, "llvm-symbolizer-*")):
            suffix = path.rsplit("-", 1)[1]
            if suffix.isdigit() and os.access(path, os.X_OK):
                versioned.append((int(suffix), path))
    return max(versioned)[1] if versioned else None


def symbols_for(module, folder, arch):
    """The file llvm-symbolizer reads for a module, or None."""
    candidates = [module + ".debug"]
    if arch:
        # The DWARF file is named after the binary dsymutil read, ApplicationMain for the game
        dwarf = os.path.join(folder, module + "-" + arch + ".dSYM", "Contents", "Resources", "DWARF")
        candidates += [os.path.relpath(path, folder) for path in sorted(glob.glob(os.path.join(glob.escape(dwarf), "*")))]
    candidates.append(module)
    for candidate in candidates:
        path = os.path.join(folder, candidate)
        if os.path.isfile(path):
            return path
    return None


def symbolize(symbolizer, path, addresses):
    """Function names for addresses in one module, by address."""
    # Each frame is a return address: one less is in the call
    queries = ["0x%x" % (int(address, 16) - 1) for address in addresses]
    result = subprocess.run(
        [symbolizer, "--obj=" + path, "--output-style=JSON", "--functions=linkage", "--demangle"] + queries,
        capture_output=True, text=True, check=False)
    # One JSON array for all the addresses, or one object a line on older versions
    try:
        entries = json.loads(result.stdout)
        if isinstance(entries, dict):
            entries = [entries]
    except ValueError:
        entries = []
        for line in result.stdout.splitlines():
            try:
                entries.append(json.loads(line))
            except ValueError:
                entries.append({})
    names = {}
    for address, entry in zip(addresses, entries):
        frames = entry.get("Symbol", []) if isinstance(entry, dict) else []
        # An inlined call gives several: innermost first
        described = []
        for frame in frames:
            function = frame.get("FunctionName") or ""
            if not function or function == "??":
                continue
            where = frame.get("FileName") or ""
            if where and frame.get("Line"):
                function += " (%s:%d)" % (where, frame["Line"])
            described.append(function)
        if described:
            names[address] = " < ".join(described)
    if result.returncode != 0 and not names:
        sys.stderr.write("llvm-symbolizer failed on %s: %s\n" % (path, result.stderr.strip()))
    return names


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("log", help="the game's session log")
    parser.add_argument("symbols", help="the folder with the release's symbols and modules")
    parser.add_argument("--arch", help="macOS: x86_64 or arm64, the dSYM to read")
    args = parser.parse_args()

    symbolizer = find_symbolizer()
    if not symbolizer:
        sys.exit("llvm-symbolizer not found: install LLVM")

    with open(args.log, encoding="utf-8", errors="replace") as file:
        lines = file.read().splitlines()

    wanted = {}
    for line in lines:
        match = FRAME.search(line)
        if match:
            wanted.setdefault(match["module"], set()).add(match["address"].lower())

    names = {}
    missing = []
    for module, addresses in wanted.items():
        path = symbols_for(module, args.symbols, args.arch)
        if path is None:
            missing.append(module)
            continue
        for address, name in symbolize(symbolizer, path, sorted(addresses)).items():
            names[(module, address)] = name

    for line in lines:
        match = FRAME.search(line)
        name = match and names.get((match["module"], match["address"].lower()))
        print(line + "  " + name if name else line)

    for module in missing:
        sys.stderr.write("no symbols for %s in %s\n" % (module, args.symbols))


if __name__ == "__main__":
    main()
