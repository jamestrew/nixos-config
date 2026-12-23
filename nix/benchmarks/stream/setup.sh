#!/usr/bin/env bash
# Run from the nix flake root. Keep all models, transcripts and logs outside Git.
set -euo pipefail
umask 077
work=$(mktemp -d /tmp/stream.XXXXXXXX)
echo "$work"
nix build --no-link --print-out-paths --impure --expr \
  '((builtins.getFlake (toString ./.)).nixosConfigurations.nixos.pkgs.llama-cpp.override { vulkanSupport = true; })' > "$work/build"
cd "$work"
"$(cat build)/bin/llama-server" --list-devices
fetch() {
  curl -fsSL --retry 3 "https://huggingface.co/$1/resolve/$2/$3" -o "$3"
}
stream() (
  mkdir "$1"
  cd "$1"
  for file in prompts.json chat_template.jinja SHA256SUMS "$1-vocabulary-q4_k_m.gguf"; do
    fetch "whisperstream/$1" "$2" "$file"
  done
  sha256sum --check --ignore-missing SHA256SUMS
)
stream stream-1-mini 86aa3f21ca77a12746e4f69c7e95728ca462049b
stream stream-1 3cf986bb6a4612484c9b7330c7b24c03cd34e67c
mkdir judge
cd judge
fetch Qwen/Qwen3-8B-GGUF 7c41481f57cb95916b40956ab2f0b139b296d974 Qwen3-8B-Q4_K_M.gguf
echo 'd98cdcbd03e17ce47681435b5150e34c1417f50b5c0019dd560e4882c5745785  Qwen3-8B-Q4_K_M.gguf' | sha256sum -c
