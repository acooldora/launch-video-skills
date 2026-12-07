#!/usr/bin/env python3
"""One isolated request: no system prompt, no tools, one user message. Streams the answer to a file.

usage: ANTHROPIC_API_KEY=... raw_call.py <prompt.txt> <answer.md>
"""
import json
import os
import sys
import urllib.request

prompt = open(sys.argv[1], encoding="utf-8").read()
body = {
    "model": "claude-opus-5-5",
    "max_tokens": int(os.environ.get("MAX_TOKENS", "64000")),
    "thinking": {"type": "adaptive"},
    "output_config": {"effort": "high"},
    "stream": True,
    "messages": [{"role": "user", "content": prompt}],
}
req = urllib.request.Request(
    "https://api.anthropic.com/v1/messages",
    data=json.dumps(body).encode(),
    headers={
        "x-api-key": os.environ["ANTHROPIC_API_KEY"],
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
    },
)
text, stop = [], None
with urllib.request.urlopen(req, timeout=1800) as r:
    for raw in r:
        line = raw.decode("utf-8", "ignore").strip()
        if not line.startswith("data:"):
            continue
        ev = json.loads(line[5:])
        if ev.get("type") == "content_block_delta" and ev["delta"].get("type") == "text_delta":
            text.append(ev["delta"]["text"])
        elif ev.get("type") == "message_delta":
            stop = ev["delta"].get("stop_reason")
open(sys.argv[2], "w", encoding="utf-8").write("".join(text))
print("stop_reason:", stop, "chars:", len("".join(text)))
