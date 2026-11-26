"""Run with python3 omarchy/test-packages.py; no system packages are changed."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


with tempfile.TemporaryDirectory() as temporary:
    root = Path(temporary)
    (root / "omarchy").mkdir()
    (root / "bin").mkdir()
    (root / "base/install").mkdir(parents=True)
    shutil.copy(Path(__file__).resolve().parents[1] / "omarchy-packages.sh", root)
    (root / "base/install/base.packages").write_text("bundled # stock\n")
    for source, content in {
        "pacman": "# curated\nexisting\n",
        "aur": "existing-aur\n",
        "drop": "dropped\n",
    }.items():
        (root / f"omarchy/packages.{source}").write_text(content)
    commands = {
        "omarchy": "exit 0",
        "pacman": """case "$1" in
  -Qqen) printf '%s\\n' bundled existing dropped accepted rejected ;;
  -Qqem) printf '%s\\n' existing-aur accepted-aur ;;
  *) exit 2 ;;
esac""",
    }
    for name, body in commands.items():
        path = root / "bin" / name
        path.write_text("#!/bin/bash\n" + body + "\n")
        path.chmod(0o755)
    env = os.environ | {
        "PATH": f"{root / 'bin'}:{os.environ['PATH']}",
        "OMARCHY_PATH": str(root / "base"),
    }
    def run(answers):
        return subprocess.run(
            ["bash", str(root / "omarchy-packages.sh"), "update"],
            env=env, input=answers, text=True, capture_output=True,
        )

    first = run("y\nn\ny\n")
    assert first.returncode == 0, first.stderr
    assert (root / "omarchy/packages.pacman").read_text() == "# curated\nexisting\naccepted\n"
    assert (root / "omarchy/packages.aur").read_text() == "existing-aur\naccepted-aur\n"
    assert "bundled" not in first.stdout and "dropped" not in first.stdout
    second = run("n\n")
    assert second.returncode == 0, second.stderr
    assert second.stdout.count("Add ") == 1, second.stdout
    assert run("").returncode != 0
    print("PASS: bundled/dropped exclusions, classification, review, comments, reruns, and EOF")
