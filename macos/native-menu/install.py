#!/usr/bin/env python3
"""Build the command-line helper used by OmniWM's exported native menu commands."""
from pathlib import Path
import hashlib
import os
import subprocess
import tempfile

root = Path(__file__).resolve().parent
binary = Path.home() / ".local/bin/dotfiles-native-menu"
stamp = Path.home() / ".local/state/dotfiles/native-menu/build-source.sha256"
digest = hashlib.sha256((root / "main.swift").read_bytes() + Path(__file__).read_bytes()).hexdigest()
if binary.is_file() and stamp.exists() and stamp.read_text().strip() == digest:
    subprocess.run([str(binary), "--self-test"], check=True)
    print(f"Already installed {binary}")
    raise SystemExit(0)
binary.parent.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix="dotfiles-native-menu-", dir=binary.parent) as directory:
    built = Path(directory) / binary.name
    subprocess.run(["xcrun", "swiftc", "-O", str(root / "main.swift"), "-o", str(built)], check=True)
    subprocess.run([str(built), "--self-test"], check=True)
    os.replace(built, binary)
stamp.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
stamp.write_text(digest + "\n")
print(f"Installed {binary}")
