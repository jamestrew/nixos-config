# Stream-1 Mini for Hex

This is a standalone user service for jt (UID 1000). It keeps the Q4_K_M model on Vulkan and listens only on a private Unix socket. From the flake root, build and enable it without switching the system.

```sh
nix build --impure --expr 'import ./modules/sys/hex-stream { pkgs = (builtins.getFlake (toString ./.)).nixosConfigurations.nixos.pkgs; }' --out-link "$HOME/.local/share/hex-stream-mini"
systemctl --user enable --now "$HOME/.local/share/hex-stream-mini/hex-stream-mini.service"
curl --unix-socket "$XDG_RUNTIME_DIR/hex-stream-mini/server.sock" http://localhost/health
```

For a fresh Hex workspace, copy stream.js and the built prompts.json into ~/.config/hex as stream.js and stream-prompts.json. Copy the included hex.config.js into the same directory, or merge its import and stream-mini registration into an existing config. Keep the existing trailing-space step last. Run `hex commands check` and add Stream-1 Mini to Global in Output. Hex requires the person using it to approve program execution after config changes. The helper sends text to curl via stdin, with proxies and curl configuration disabled.

Once approved, turn off "Clean up what I say" to avoid processing twice. If the server fails or the transform times out, Hex passes the input through. Restore built-in cleanup before disabling the transformation.

```sh
hex settings set clean_up_what_i_say on
mode=$(hex settings get dictation_processing.default_mode --json | jq -ce '.settings[0].value | .transformations -= ["stream-mini"]')
hex settings set dictation_processing.default_mode "$mode"
systemctl --user disable --now hex-stream-mini.service
```
