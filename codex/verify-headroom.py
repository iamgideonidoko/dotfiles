#!/usr/bin/env python3
"""Check local lossless compression and prefix stability without calling an LLM."""
import json
import os
import urllib.request


def main():
    host = os.environ.get("HEADROOM_HOST", "127.0.0.1")
    port = os.environ.get("HEADROOM_PORT", "8788")
    base = f"http://{host}:{port}"
    opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
    with opener.open(base + "/readyz", timeout=5) as response:
        assert response.status == 200, "Headroom proxy is not ready"
    original = [{"id": n, "status": "ok", "message": f"Unique record {n}"} for n in range(300)]
    prefix = {"role": "user", "content": "Preserve every unique record and its exact value."}
    messages = [prefix, {"role": "tool", "tool_call_id": "check",
                         "content": json.dumps(original, indent=2)}]
    request = urllib.request.Request(base + "/v1/compress", method="POST",
                                    headers={"Content-Type": "application/json"},
                                    data=json.dumps({"model": "gpt-6.1-sol", "messages": messages,
                                                     "config": {"mode": "lossless", "frozen_message_count": 1}}).encode())
    with opener.open(request, timeout=60) as response:
        result = json.load(response)
    assert result["messages"][0] == prefix, "Frozen prefix changed"
    assert json.loads(result["messages"][1]["content"]) == original, "Lossless mode changed record data"
    assert not result.get("ccr_hashes"), "Lossless mode produced retrieval hashes"
    assert "<<ccr:" not in json.dumps(result["messages"]), "Lossless mode produced a retrieval marker"
    print("headroom-verify: proxy ready; all 300 records preserved; prefix unchanged; no retrieval markers")


if __name__ == "__main__":
    main()
