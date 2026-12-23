{
  isLinux,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  environment.systemPackages =
    with pkgs;
    [
      vim
      wget
      nix-index
      nix-prefetch
      curl
      brave
      google-chrome
      git
      tmux
      bacon
      hyperfine
      bat
      ripgrep
      fd
      sd
      tree
      file
      sqlite
      nh
      tldr
      jq
      socat
      lsof
      tokei
      devenv
      sops
      dust
      inetutils
      htop
      (fenix.complete.withComponents [
        "cargo"
        "clippy"
        "rust-src"
        "rustc"
        "rustfmt"
      ])
      rust-analyzer-nightly
      gcc
      clang
      gnumake
      cmake
      gettext
      ninja
      ccache
      imagemagick
      ffmpeg
      discord
      fzf
      television
      yazi
      nodejs_24
      yarn
      openssh
      unzip
      zip
      tree-sitter
      go
      python314
      ruff
      ty
      uv
      delta
      starship
      docker
      luajit
      luajitPackages.luarocks
      lua51Packages.lua
      lua-language-server
      stylua
      luajitPackages.luacheck
      emmylua-ls
      emmylua-check
      inputs.llm-agents.packages.${system}.claude-code
      inputs.llm-agents.packages.${system}.codex
      inputs.llm-agents.packages.${system}.chatgpt
      inputs.llm-agents.packages.${system}.pi
      inputs.llm-agents.packages.${system}.copilot-language-server
      inputs.llm-agents.packages.${system}.agent-browser
      inputs.llm-agents.packages.${system}.t3code
      inputs.llm-agents.packages.${system}.t3code-desktop
      inputs.llm-agents.packages.${system}.handy
      whisper-cpp
      bash-language-server
      nil
      nixfmt
      basedpyright
      gopls
      libclang
      typescript
      bun
      pnpm
      typescript
      emmet-language-server
      markdownlint-cli
      taplo
      biome
      vscode-langservers-extracted
      tailwindcss-language-server
      zls
      (if isLinux then vlc else vlc-bin)
    ]
    ++ lib.optionals isLinux [
      gimp
      libnotify
      thunar
      qalculate-gtk
      qbittorrent
      udiskie
      gparted
      gnome-disk-utility
      exfatprogs
      # Temporarily disabled pending:
      # https://github.com/NixOS/nixpkgs/pull/540742
      # Test with:
      # nix build --no-link github:NixOS/nixpkgs/nixos-unstable#python314Packages.patool
      # bottles
      dotool
      wtype
      zathura
      kooha
      flameshot
      pear-desktop
      # Discord returns 40333 for Linux Chromium on some NordVPN servers.
      (vesktop.overrideAttrs (old: {
        postFixup = (old.postFixup or "") + ''
          wrapProgram "$out/bin/vesktop" --add-flags "--user-agent-os windows"
        '';
      }))
    ];
}
