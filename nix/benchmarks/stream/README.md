# Replaying Hex dictations

Run from the Nix flake root. The setup downloads about 6.8 GB, including a local Qwen3-8B judge. Keep the printed private working directory outside the repository. It holds private transcripts, outputs, server logs and a temporary API key. Delete it after saving aggregate results. Never share those files.

```sh
bash benchmarks/stream/setup.sh
export PYTHONPATH="$PWD/benchmarks/stream"
cd /tmp/stream.XXXXXXXX  # substitute the directory printed above
nice -n 15 python3 -m hex_eval
nice -n 15 python3 -m run stream-1-mini/gpu/syn stream-1-mini/cpu/syn stream-1/gpu/syn stream-1/cpu/syn
python3 -m summary
grep 'offloaded' *-syn.log
# On this desktop GPU won every length band.
nice -n 15 python3 -m run stream-1-mini/gpu/real stream-1/gpu/real
nice -n 15 python3 -m review
nice -n 15 python3 -m corrections
python3 -m audit
python3 -m summary
```

The first run snapshots nonempty Hex history. Start in a fresh private directory to refresh it. Do not run two servers in the same working directory. The review expects both GPU results. Each run replaces its own result files. The summary prints median and nearest-rank p95 milliseconds, then median prompt and generation tokens per second. Bands 0 to 2 mean up to 20, 21–80 and over 80 words. The synthetic score ignores punctuation and case and normalizes three equivalent number formats. For the review codebook see the rubric in [review.py](review.py). Candidate indices 0, 1 and 2 mean saved Hex, Mini and full Stream-1. Synthetic review uses headless Hex. Check the judge against the synthetic references before interpreting private-history scores.
