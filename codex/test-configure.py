#!/usr/bin/env python3
"""Check MCP isolation, preservation, and repeatable configuration updates."""
import importlib.util
from pathlib import Path
import sys
import tempfile
import tomllib

sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location("configure", Path(__file__).with_name("configure.py"))
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
source = '''model = "gpt-6.1-sol"
[mcp_servers.serena]
command = "uvx"
[mcp_servers.academic_integrity]
command = "integrity-mcp"
[mcp_servers.aegis_integrity.env]
HF_HUB_OFFLINE = "1"
[mcp_servers.slack]
url = "https://mcp.slack.com/mcp"
[mcp_servers.playwright]
command = "old-command"
[mcp_servers.playwright.env]
OLD_SETTING = "1"
[plugins.documents]
enabled = true
'''
updated = module.configure(source)
data = tomllib.loads(updated)
managed = tomllib.loads((module.ROOT / "mcp.config.toml").read_text())["mcp_servers"]
assert data["mcp_servers"] == {"serena": {"command": "uvx"}, **managed}
assert data["plugins"]["documents"]["enabled"]
assert data["model"] == "gpt-6.1-sol"
assert '# [mcp_servers.aegis_integrity.env]' in updated
assert '# url = "https://mcp.slack.com/mcp"' in updated
assert module.configure(updated) == updated
for name in module.PROFILES:
    tomllib.loads((module.ROOT / f"{name}.config.toml").read_text())
with tempfile.TemporaryDirectory() as directory:
    root = Path(directory)
    target = root / "shell"
    target.write_text("original\n")
    target.chmod(0o600)
    link = root / ".zshrc"
    link.symlink_to(target)
    backup = root / "backup"
    module.write(link, "first\n", backup)
    module.write(link, "second\n", backup)
    assert link.is_symlink()
    assert target.read_text() == "second\n"
    assert (backup / ".zshrc").read_text() == "original\n"
    assert target.stat().st_mode & 0o777 == 0o600
print("agent-test: MCP isolation, preservation, idempotence, profiles, backups, symlinks OK")
