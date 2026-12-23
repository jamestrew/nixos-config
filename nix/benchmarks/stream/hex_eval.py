import json
import subprocess
import time

from run import hex_dir, snapshot, synthetic

with subprocess.Popen(
    [
        "hex",
        "dev",
        "cleanup-eval",
        "--model-dir",
        hex_dir / "models/cleanup-v3",
        "--asr",
        "qwen3",
    ],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE,
    text=True,
) as proc:

    def measure(i, x, band):
        payload = json.dumps({"id": str(i), "text": x})
        start = time.monotonic()
        print(payload, file=proc.stdin, flush=True)
        result = json.loads(proc.stdout.readline())
        return {
            "i": i,
            "band": band,
            "text": result["rendered"],
            "ms": 1000 * (time.monotonic() - start),
            "internal": result["latency_ms"],
        }

    measure(-1, "Hello there.", 0)
    with open("hex-syn.jsonl", "w") as out:
        for b, i, x, _ in synthetic():
            print(json.dumps(measure(i, x, b)), file=out)
    with open("hex-real.jsonl", "w") as out:
        for i, (x, final) in enumerate(snapshot()):
            r = measure(i, x, int(len(x.split()) > 20) + int(len(x.split()) > 80))
            r["matches"] = r["text"] == final
            r["text"] = final
            print(json.dumps(r), file=out)
    proc.stdin.close()
