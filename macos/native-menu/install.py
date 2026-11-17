#!/usr/bin/env python3
"""Build and register the native menu helper; keep generated binaries outside Git."""
from pathlib import Path
import hashlib
import plistlib
import subprocess
import tempfile
import shutil

root = Path(__file__).resolve().parent
app = Path.home() / "Applications/Dotfiles Native Menu.app"
app.parent.mkdir(parents=True, exist_ok=True)
registration = "/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
digest = hashlib.sha256((root / "main.swift").read_bytes() + Path(__file__).read_bytes()).hexdigest()
stamp = Path.home() / ".local/state/dotfiles/native-menu/build-source.sha256"
if app.exists():
    info = plistlib.loads((app / "Contents/Info.plist").read_bytes())
    if info.get("CFBundleIdentifier") != "dev.dotfiles.native-menu":
        raise SystemExit(f"Refusing to replace an unrelated app: {app}")
# Avoid replacing an unchanged app: macOS grants are bound to its code signature.
if app.exists() and stamp.exists() and stamp.read_text().strip() == digest:
    verified = subprocess.run(["codesign", "--verify", "--strict", str(app)], capture_output=True)
    if verified.returncode == 0:
        subprocess.run([registration, "-f", str(app)], check=True)
        print(f"Already installed {app}; retained existing signature and permissions")
        raise SystemExit(0)
with tempfile.TemporaryDirectory(prefix="dotfiles-native-menu-") as temporary:
    built = Path(temporary) / app.name
    executable = built / "Contents/MacOS/native-menu"
    executable.parent.mkdir(parents=True)
    subprocess.run(["xcrun", "swiftc", "-O", str(root / "main.swift"), "-o", str(executable)], check=True)
    subprocess.run([str(executable), "--self-test"], check=True)
    (built / "Contents/Info.plist").write_bytes(plistlib.dumps({
        "CFBundleIdentifier": "dev.dotfiles.native-menu", "CFBundleName": "Dotfiles Native Menu",
        "CFBundleExecutable": "native-menu", "CFBundlePackageType": "APPL",
        "CFBundleVersion": "1", "CFBundleShortVersionString": "1.0", "LSBackgroundOnly": True,
        "CFBundleURLTypes": [{"CFBundleURLName": "Dotfiles Native Menu", "CFBundleURLSchemes": ["dotfiles-native-menu"]}],
    }))
    subprocess.run(["codesign", "--force", "--sign", "-", str(built)], check=True)
    # Stop only the previous helper, so an update uses the newly built executable.
    subprocess.run(["pkill", "-f", str(app / "Contents/MacOS/native-menu")], check=False)
    if app.exists(): shutil.rmtree(app)
    shutil.copytree(built, app)
subprocess.run([registration, "-f", str(app)], check=True)
stamp.parent.mkdir(parents=True, exist_ok=True, mode=0o700)
stamp.write_text(digest + "\n")
print(f"Installed {app}")
