#!/usr/bin/env python3
"""Summarize recent local usage without exposing conversation contents."""
import json
from pathlib import Path

files = sorted((Path.home() / ".codex/sessions").glob("**/*.jsonl"),
               key=lambda path: path.stat().st_mtime, reverse=True)
shown = 0
for path in files[:40]:
    usage = limits = None
    model = "unknown"
    for line in path.open():
        try:
            event = json.loads(line)
        except ValueError:
            continue
        payload = event.get("payload", {})
        if event.get("type") == "turn_context":
            model = payload.get("model", model)
        if event.get("type") == "event_msg" and payload.get("type") == "token_count":
            usage = (payload.get("info") or {}).get("total_token_usage", usage)
            limits = payload.get("rate_limits") or limits
    if not usage or model == "codex-auto-review":
        continue
    inputs = usage.get("input_tokens", 0)
    cached = usage.get("cached_input_tokens", 0)
    print(json.dumps({"session": path.stem[8:27], "model": model,
                      "input_tokens": inputs, "cached_input_tokens": cached,
                      "cache_percent": round(100 * cached / inputs, 1) if inputs else 0,
                      "output_tokens": usage.get("output_tokens", 0),
                      "reasoning_tokens": usage.get("reasoning_output_tokens", 0),
                      "limits_snapshot": limits}, separators=(",", ":")))
    shown += 1
    if shown == 5:
        break
print("Limits are shared account snapshots, not per-session attribution. No savings claim is inferred.")
