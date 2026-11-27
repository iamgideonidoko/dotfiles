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
    shutil.copy(Path(__file__).resolve().parents[1] / "omarchy-packages.sh", root)
    manifests = {"pacman": "# curated\nexisting # keep\nmissing\n", "aur": "existing-aur\n"}
    for source, content in manifests.items():
        (root / f"omarchy/packages.{source}").write_text(content)
    (root / "omarchy/executors.tsv").write_text(
        "updated\ttrue\tfalse\tprintf updated >> \"$EXECUTOR_TEST_LOG\"\n"
        "missing\tfalse\tfalse\tfalse\n"
        "setup-only\ttrue\tfalse\n"
    )
    commands = {
        "omarchy": "exit 0",
        "mise": '[ "$*" = upgrade ] || exit 1',
        "pacman": 'case "$3" in existing|existing-aur) exit 0 ;; *) exit 1 ;; esac',
        "yay": 'printf "%s\\n" "$@" > "$UPDATE_TEST_LOG"\nexit "${UPDATE_TEST_STATUS:-0}"',
    }
    for name, body in commands.items():
        path = root / "bin" / name
        path.write_text("#!/bin/bash\n" + body + "\n")
        path.chmod(0o755)
    log = root / "calls"
    env = os.environ | {
        "PATH": f"{root / 'bin'}:{os.environ['PATH']}",
        "UPDATE_TEST_LOG": str(log),
        "EXECUTOR_TEST_LOG": str(root / "executor-calls"),
    }
    def run(**overrides):
        return subprocess.run(
            ["bash", str(root / "omarchy-packages.sh"), "update"],
            env=env | overrides, text=True, capture_output=True,
        )

    result = run()
    assert result.returncode == 0, result.stderr
    assert log.read_text().splitlines() == ["-S", "--needed", "--", "existing", "existing-aur"]
    assert (root / "executor-calls").read_text() == "updated"
    assert "Skipping missing" in result.stdout
    for source, content in manifests.items():
        assert (root / f"omarchy/packages.{source}").read_text() == content
    assert run(UPDATE_TEST_STATUS="7").returncode == 7
    log.unlink()
    for source in manifests:
        (root / f"omarchy/packages.{source}").write_text("missing\n")
    assert run().returncode == 0
    assert not log.exists()
    (root / "omarchy/executors.tsv").write_text("failure\ttrue\tfalse\texit 9\n")
    assert run().returncode == 9
    print("PASS: installed packages only, both manifests, no edits, failures, empty selection")
