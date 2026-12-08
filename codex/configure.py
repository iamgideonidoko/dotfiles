#!/usr/bin/env python3
"""Apply the small, owned portion of Codex configuration; preserve other settings."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import tomllib
from datetime import datetime

ROOT = Path(__file__).resolve().parent
ACADEMIC = {"academic_integrity", "aegis_integrity", "athenaeum_academic"}
OPTIONAL = {"headroom", "notion", "atlassian", "jam", "slack"}
PROFILES = ("economy", "deep", "work", "headroom")


def configure(text):
    managed = (ROOT / "mcp.config.toml").read_text()
    managed_servers = tomllib.loads(managed)["mcp_servers"]
    sections = re.split(r"(?m)(?=^\[)", text)
    result = []
    for section in sections:
        header = section.splitlines()[0] if section else ""
        match = re.match(r"\[mcp_servers\.([\w-]+)(?:\.[^\]]+)?\]", header)
        if match and match[1] in managed_servers:
            continue
        if match and match[1] in ACADEMIC | OPTIONAL:
            section = "".join("# " + line if line.strip() else line
                              for line in section.splitlines(keepends=True))
        result.append(section)
    updated = "".join(result).rstrip() + "\n\n" + managed.rstrip() + "\n"
    tomllib.loads(updated)
    return updated


def write(path, content, backup):
    if path.exists() and path.read_text() == content:
        return
    if path.exists():
        backup.mkdir(parents=True, exist_ok=True)
        if not (backup / path.name).exists():
            shutil.copy2(path, backup / path.name)
    path.parent.mkdir(parents=True, exist_ok=True)
    # Preserve symlinks such as ~/.zshrc rather than replacing their targets accidentally.
    target = path.resolve() if path.is_symlink() else path
    mode = target.stat().st_mode & 0o777 if target.exists() else 0o600
    fd, name = tempfile.mkstemp(dir=target.parent, prefix=target.name + ".tmp.")
    try:
        with os.fdopen(fd, "w") as stream:
            stream.write(content)
        os.chmod(name, mode)
        os.replace(name, target)
    finally:
        if os.path.exists(name):
            os.unlink(name)


def verify(home):
    config = tomllib.loads((home / ".codex/config.toml").read_text())
    servers = config.get("mcp_servers", {})
    managed = tomllib.loads((ROOT / "mcp.config.toml").read_text())["mcp_servers"]
    for name, settings in managed.items():
        assert servers.get(name) == settings, f"Managed MCP differs: {name}"
    assert not ACADEMIC.intersection(servers), "Academic MCP registrations remain"
    assert not OPTIONAL.intersection(servers), "Optional MCPs should be commented out"
    hooks = json.loads((home / ".codex/hooks.json").read_text())
    commands = [hook.get("command", "") for group in hooks.get("hooks", {}).get("PreToolUse", [])
                for hook in group.get("hooks", [])]
    assert any("rtk" in command for command in commands), "RTK PreToolUse hook missing"
    probe = {"hook_event_name": "PreToolUse", "permission_mode": "default", "tool_name": "Bash",
             "tool_input": {"command": "git status --short"}, "cwd": str(ROOT.parent)}
    rewrite = subprocess.run(["rtk", "hook", "codex"], input=json.dumps(probe),
                             text=True, capture_output=True, check=True)
    replacement = json.loads(rewrite.stdout)["hookSpecificOutput"]["updatedInput"]["command"]
    assert replacement == "rtk git status --short", "RTK hook did not rewrite the probe"
    for name in PROFILES:
        assert (home / f".codex/{name}.config.toml").read_text() == (ROOT / f"{name}.config.toml").read_text()
    agents = (home / ".codex/AGENTS.md").read_text()
    assert agents == (ROOT / "AGENTS.md").read_text().replace("__HOME__", str(home))
    for name in ("caveman", "ponytail"):
        assert (home / f".agents/skills/{name}/SKILL.md").is_file(), f"Missing {name} skill"
    print("agent-verify: config, profiles, skills, and RTK hook OK")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    home = Path.home()
    if args.check:
        verify(home)
        return
    backup = home / ".codex/backups" / datetime.now().strftime("optimization-%Y%m%d-%H%M%S-%f")
    config_path = home / ".codex/config.toml"
    write(config_path, configure(config_path.read_text() if config_path.exists() else ""), backup)
    for name in PROFILES:
        write(home / f".codex/{name}.config.toml", (ROOT / f"{name}.config.toml").read_text(), backup)
    for shell in (".bashrc", ".profile", ".zshrc"):
        path = home / shell
        if path.exists():
            content = re.sub(r"(?ms)^# >>> headroom persistent env >>>\n.*?^# <<< headroom persistent env <<<\n?", "", path.read_text())
            write(path, content, backup)
    # RTK merges its own hook with existing hooks; leave permission and status hooks intact.
    for name in ("hooks.json", "AGENTS.md"):
        if (home / ".codex" / name).exists():
            backup.mkdir(parents=True, exist_ok=True)
            shutil.copy2(home / ".codex" / name, backup / name)
    subprocess.run(["rtk", "init", "--global", "--codex"], check=True)
    write(home / ".codex/AGENTS.md", (ROOT / "AGENTS.md").read_text().replace("__HOME__", str(home)), backup)
    verify(home)
    print(f"Backups: {backup}")


if __name__ == "__main__":
    main()
