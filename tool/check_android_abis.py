"""Check a standalone release APK contains usable native code for every Flutter ABI."""

import sys
from pathlib import PurePosixPath
from zipfile import ZipFile

# ELF class (32/64 bit) and e_machine. The ABI folder alone proves neither.
targets = {"armeabi-v7a": (1, 40), "arm64-v8a": (2, 183), "x86_64": (2, 62)}
libraries = {abi: set() for abi in targets}
with ZipFile(sys.argv[1]) as apk:
    for entry in apk.namelist():
        parts = PurePosixPath(entry).parts
        if len(parts) != 3 or parts[0] != "lib" or not parts[2].endswith(".so"):
            continue
        abi, name = parts[1:]
        if abi not in targets:
            continue
        with apk.open(entry) as library:
            header = library.read(20)
        if (len(header) < 20 or header[:4] != b"\x7fELF" or header[5] != 1
                or (header[4], int.from_bytes(header[18:20], "little")) != targets[abi]):
            sys.exit(f"Invalid native binary for {abi}: {name}")
        libraries[abi].add(name)

# Wyrd ships the Flutter runtime, its AOT app, SQLite and native plugins.
# Catch a plugin that silently dropped one architecture in an upgrade.
required = {"libapp.so", "libflutter.so", "libsqlite3.so"}.union(*libraries.values())
for abi, files in libraries.items():
    if missing := required - files:
        sys.exit(f"Incomplete APK for {abi}: missing {', '.join(sorted(missing))}")
    print(f"{abi}: verified {len(files)} native libraries")
