{ pkgs }:
let
  llama = pkgs.llama-cpp.override { vulkanSupport = true; };
  fetch =
    name: sha256:
    pkgs.fetchurl {
      url = "https://huggingface.co/whisperstream/stream-1-mini/resolve/86aa3f21ca77a12746e4f69c7e95728ca462049b/${name}";
      inherit sha256;
    };
  weights = fetch "stream-1-mini-vocabulary-q4_k_m.gguf" "32bef61bdbc98787ac278d96a2aad120a9fc61f588f1f0a4746441e9d6d89ae7";
  template = fetch "chat_template.jinja" "f50aaf2c17f8309032eaf48bb97349c02c01ceab6aaa70c8263bbfa0fc758050";
  prompts = fetch "prompts.json" "ddf06019919b44b4c4cab2d9a1ac240c5ac8561dd83134f1c1a68fc58a924322";
in
pkgs.runCommand "hex-stream-mini" { } ''
  mkdir -p $out/bin
  ln -s ${prompts} $out/prompts.json
  ln -s ${pkgs.curl}/bin/curl $out/bin/curl
  cat > $out/hex-stream-mini.service <<UNIT
  [Unit]
  Description=Stream-1 Mini for Hex dictation
  [Service]
  RuntimeDirectory=hex-stream-mini
  RuntimeDirectoryMode=0700
  UMask=0077
  ExecStart=${llama}/bin/llama-server --host %t/hex-stream-mini/server.sock --no-webui -m ${weights} --chat-template-file ${template} -ngl 99 -t 6 -c 4096 -b 256 -np 1 --jinja -lv 4
  StandardOutput=null
  StandardError=null
  Restart=on-failure
  RestartSec=5
  [Install]
  WantedBy=default.target
  UNIT
''
