"""Run from a private directory with downloaded models and a build path file."""

import contextlib
import json
import os
import random
import secrets
import socket
import subprocess
import sys
import time
from pathlib import Path
from urllib.request import Request, urlopen

os.umask(0o077)
if Path.cwd().stat().st_mode & 0o077:
    sys.exit("Run in a private directory (mode 700)")
hex_dir = Path.home() / ".local/share/hex"
clock = time.monotonic
models = ["stream-1-mini", "stream-1"]


def snapshot():
    if not Path("inputs.json").exists():
        rows = json.loads((hex_dir / "history.json").read_text())["entries"]
        data = [(r["raw_text"], r["final_text"]) for r in rows if r["raw_text"].strip()]
        Path("inputs.json").write_text(json.dumps(data))
    return json.loads(Path("inputs.json").read_text())


@contextlib.contextmanager
def server(model, gpu, tag):
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        port = s.getsockname()[1]
    key = secrets.token_hex(24)
    Path("key").write_text(key)
    url = f"http://127.0.0.1:{port}"
    binary = Path(Path("build").read_text().strip()) / "bin/llama-server"
    weights = next(Path(model).glob("*.gguf"))
    args = [
        binary,
        "-m",
        weights,
        "--host",
        "127.0.0.1",
        "--port",
        str(port),
        "--api-key-file",
        "key",
        "--no-webui",
        "-lv",
        "4",
        "-c",
        "4096",
        "-b",
        "256",
        "-np",
        "1",
        "-t",
        "6",
        "-ngl",
        "99" if gpu else "0",
        "--jinja",
    ]
    if model.endswith("mini"):
        args += ["--chat-template-file", Path(model) / "chat_template.jinja"]
    else:
        args += ["--reasoning", "off"]

    def chat(messages, limit=512, **extra):
        body = dict(
            messages=messages,
            temperature=0,
            top_k=1,
            top_p=1,
            repeat_penalty=1,
            max_tokens=limit,
            cache_prompt=True,
            chat_template_kwargs={"enable_thinking": False},
            **extra,
        )
        req = Request(
            url + "/v1/chat/completions",
            json.dumps(body).encode(),
            {"Content-Type": "application/json", "Authorization": "Bearer " + key},
        )
        start = clock()
        with urlopen(req, timeout=120) as response:
            result = json.load(response)
        ms = (clock() - start) * 1000
        choice = result["choices"][0]
        text = choice["message"]["content"].strip()
        return {
            "text": text,
            "ok": bool(text) and choice["finish_reason"] == "stop",
            "ms": ms,
            "timing": result["timings"],
        }

    start = clock()
    with open(tag + ".log", "w") as log:
        proc = subprocess.Popen(args, stdout=log, stderr=log)
        try:
            while True:
                if proc.poll() is not None or clock() - start > 180:
                    raise RuntimeError(tag + " startup failed")
                try:
                    with urlopen(url + "/health", timeout=1):
                        break
                except OSError:
                    time.sleep(0.05)
            print(tag, "ready ms", round((clock() - start) * 1000), flush=True)
            yield chat
        finally:
            proc.terminate()
            try:
                proc.wait(10)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()


def synthetic():
    cases = [
        ("Send it Tuesday, sorry, Thursday morning.", "Send it Thursday morning."),
        ("Make that twelve, no, twenty tickets.", "Make that twenty tickets."),
        ("Use port 8080, actually use port 9090.", "Use port 9090."),
        ("Ask Maya, I mean Nora, to review it.", "Ask Nora to review it."),
        ("Meet at noon, scratch that, meet at two.", "Meet at two."),
        ("I want to, I need to check the build.", "I need to check the build."),
        ("Can you can you send me the notes?", "Can you send me the notes?"),
        ("Um, please review the, uh, second patch.", "Please review the second patch."),
        ("Well, um, I think we should wait.", "Well, I think we should wait."),
        (
            "The file is in the the main directory.",
            "The file is in the main directory.",
        ),
    ]
    cases += [
        (x, x)
        for x in [
            "I like the second version better.",
            "It looks like the build failed.",
            "Use a tool like ripgrep for this.",
            "Do not merge the release branch.",
            "Keep both IPv6 and IPv4 enabled.",
            "The deadline is December 23.",
            "I would like to keep the old shortcut.",
            "Never disable the backup job.",
            "Please leave the NixOS module alone.",
            "Check whether the API returns 403.",
        ]
    ]
    extra = [
        "",
        " Please check the shared notes before the meeting and let me know if anything important is missing from the draft.",
        " We still have time to make changes before the next release. The team will review the remaining items on Friday and send a summary to everyone who attended the last meeting. Please keep the original document available so that we can compare the two versions side by side. If you find a discrepancy, add a comment explaining what happened and when you first noticed it. I will follow up with the owner after lunch and update the notes before the end of the day.",
    ]
    for band, suffix in enumerate(extra):
        for i, (raw, ref) in enumerate(cases):
            yield band, i, raw + suffix, ref + suffix


def run(model, gpu, real):
    tag = f"{model}-{'gpu' if gpu else 'cpu'}-{'real' if real else 'syn'}"
    prompt = json.loads((Path(model) / "prompts.json").read_text())["chat"]
    rows = (
        [(i, x) for i, (x, _) in enumerate(snapshot())] if real else list(synthetic())
    )
    rng = random.Random(817)
    with server(model, gpu, tag) as chat, open(tag + ".jsonl", "w") as out:

        def clean(x):
            return chat(
                [
                    {"role": "system", "content": prompt},
                    {"role": "user", "content": "<TRANSCRIPT>" + x + "</TRANSCRIPT>"},
                ]
            )

        warm = clean("Um, hello there.")
        print(tag, "first", warm, flush=True)
        assert warm["ok"]
        previous = None
        for rep in range(1 if real else 5):
            rng.shuffle(rows)
            if rows[0] == previous:
                rows.reverse()
            for row in rows:
                if real:
                    i, x = row
                    band = int(len(x.split()) > 20) + int(len(x.split()) > 80)
                else:
                    band, i, x, _ = row
                words = x.split()
                parts = (
                    [x]
                    if len(words) <= 120
                    else [
                        " ".join(words[j : j + 120]) for j in range(0, len(words), 120)
                    ]
                )
                results = [clean(part) for part in parts]
                record = {
                    "i": i,
                    "band": band,
                    "rep": rep,
                    "ms": sum(r["ms"] for r in results),
                    "ok": all(r["ok"] for r in results),
                    "text": " ".join(r["text"] for r in results),
                    "timings": [r["timing"] for r in results],
                }
                print(json.dumps(record), file=out, flush=True)
                previous = row
            print(tag, rep + 1, flush=True)


if __name__ == "__main__":
    snapshot()
    for arg in sys.argv[1:]:
        name, backend, mode = arg.split("/")
        run(name, backend == "gpu", mode == "real")
