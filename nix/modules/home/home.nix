{
  config,
  isDarwin,
  lib,
  pkgs,
  ...
}:
let
  link = config.lib.file.mkOutOfStoreSymlink;
  dots = "${config.home.homeDirectory}/nixos-config/dots";
  browserCmd = if isDarwin then "open" else "xdg-open";
  npmglobal = "${config.home.homeDirectory}/.npm-global";

  # Files these apps rewrite atomically (write tmp alongside, then rename over).
  # home.file always links via the generation dir, so an out-of-store symlink is
  # two hops: ~/f -> $gen/home-files/f -> $store/hm_f -> dots/f. Claude Code
  # resolves only the first hop before placing its tmp file, landing it in the
  # read-only store (EROFS). Codex uses the same replacement pattern. Link
  # straight at each dotfile so that one hop is already somewhere writable.
  directLinks = {
    ".claude/settings.json" = "${dots}/claude/settings.json";
    ".codex/config.toml" = "${dots}/codex/config.toml";
  };
in
{

  # I don't like the read-only store symlinks
  # and I don't like managing everything via hm configs, makes making small
  # frequent changes a pita
  home.file = {
    ".config/nvim".source = link "${dots}/nvim";
    ".config/tmux".source = link "${dots}/tmux";
    ".config/rex".source = link "${dots}/rex";
    ".config/atuin".source = ../../../dots/atuin;
    ".config/starship.toml".source = ../../../dots/starship.toml;
    ".config/yazi".source = ../../../dots/yazi;
    ".vimrc".source = ../../../dots/.vimrc;
    ".local/bin/ta".source = ../../../dots/tmux/ta;
    ".agents".source = link "${dots}/agents";
    ".pi/agent".source = link "${dots}/pi-agent";
    ".claude/CLAUDE.md".source = link "${dots}/agents/AGENTS.md";
    ".claude/statusline.sh".source = link "${dots}/claude/statusline.sh";
    ".claude/notify.sh".source = link "${dots}/claude/notify.sh";
    ".claude/skills".source = link "${dots}/agents/skills";

    ".config/opencode/opencode.json".text = builtins.toJSON {
      "$schema" = "https://opencode.ai/config.json";
      permission = {
        edit = "ask";
        bash = "ask";
        webfetch = "ask";
      };
      autoupdate = false;
      share = "manual";
    };

    ".npmrc".text = ''
      prefix=${npmglobal}
      ignore-scripts=true
      allow-git=none
      audit=true
      fund=false
    '';

    ".config/pnpm/rc".text = ''
      ignore-scripts=true

      minimum-release-age=20160
    '';

    ".bunfig.toml".text = ''
      [install]
      # Bun blocks lifecycle scripts by default. Prefer per-project
      # trustedDependencies when a package genuinely needs install scripts.
    '';
  };

  home.activation.directLinks = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.concatStrings (
      lib.mapAttrsToList (target: src: ''
        run mkdir -p "$(dirname "$HOME/${target}")"
        run ln -sfn "${src}" "$HOME/${target}"
      '') directLinks
    )
  );

  home.sessionVariables = {
    EDITOR = "nvim";
    FLAKE = "$HOME/nixos-config/nix";
    NH_FLAKE = "$HOME/nixos-config/nix";
    CDPATH = "${config.home.homeDirectory}/.local/share/nvim/:$CDPATH";
    PI_SKIP_VERSION_CHECK = "1";
  };

  home.shellAliases = {
    ll = "eza -lah --git --group-directories-first";
    ls = "eza";
    cat = "bat";
    dash = "gh dash";
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/.cargo/bin"
    "${config.home.homeDirectory}/go/bin"
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/apps/neovim/bin"
    "${npmglobal}/bin" # naughty npm global install path
  ];

  programs.home-manager.enable = true;

  programs = {
    man.generateCaches = !isDarwin;

    fish = {
      enable = true;
      interactiveShellInit = ''
        set fish_greeting
        ${lib.optionalString (!isDarwin) ''
          if not set -q REX_BLOCK
            ta
          end
        ''}
      '';
      functions = {
        gitignore = "curl -sL https://www.gitignore.io/api/$argv";
        ns = {
          description = "Nix shell with multiple packages";
          body = ''
            if test (count $argv) -eq 0
                echo "Usage: ns <package1> <package2> ..."
                return 1
            end
            set -l prefixed (printf "nixpkgs#%s " $argv)
            eval nix shell --impure $prefixed
          '';
        };
        newproj = {
          description = "Create a new project with a default structure";
          body = ''
            if test (count $argv) -ne 1
                echo "Usage: newproj <project-name | git@github.com:owner/repo.git>"
                return 1
            end

            set -l proj_name $argv[1]
            set -l proj_root ~/projects
            mkdir -p $proj_root

            if string match -qr '^(git@|https://).+(\.git)?$' $proj_name
                set -l repo_path (string replace -r '\.git$' "" $proj_name)
                set -l repo_name (basename $repo_path)
                if not git clone $proj_name $proj_root/$repo_name
                    echo "Failed to clone $proj_name"
                    return $status
                end
                echo "Cloned $proj_name into $proj_root/$repo_name"
                return 0
            end

            mkdir -p $proj_root/$proj_name
            echo "Project $proj_root/$proj_name created..."
          '';
        };
        mkcd = {
          description = "Make and change into a new directory";
          body = ''
            if test (count $argv) -ne 1
                echo "Usage: mkcd <directory-name>"
                return 1
            end
            mkdir -p $argv[1]
            cd $argv[1]
          '';
        };
        cpwd = {
          description = "Copy the current working directory to the clipboard";
          body = ''
            pwd | wl-copy -n
          '';
        };
      };
    };

    atuin = {
      enable = true;
      package = pkgs.atuin;
      flags = [
        "--disable-up-arrow"
      ];
      settings = {
        search_mode = "fuzzy";
        style = "compact";
      };
    };

    starship.enable = true;
    ghostty = {
      enable = true;
      package = if isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
      settings = {
        theme = "One Half Dark";
        font-family = "JetBrains Mono";
        font-size = 11;
        window-inherit-font-size = false;
        window-decoration = isDarwin;
        mouse-scroll-multiplier = 1;
        macos-option-as-alt = true;
        async-backend = "epoll";
      };
    };
    yazi.enable = true;
    htop = {
      enable = true;
      settings = {
        show_program_path = false;
        highlight_base_name = true;
      };
    };
    eza = {
      enable = true;
      icons = "auto";
    };

    git = {
      enable = true;
      ignores = [
        ".direnv"
        ".claude/settings.local.json"
      ];
      settings = {
        user = {
          name = "James Trew";
          email = "j.trew10@gmail.com";
        };
        core.editor = "nvim";
        merge.conflictStyle = "zdiff3";
        diff = {
          colorMoved = "plain";
          algorithm = "histogram";
          renames = true;
          mnemonicPrefix = true;
        };
        color.ui = true;
        push = {
          default = "simple";
          autoSetupRemote = true;
          followTags = true;
        };
        fetch = {
          prune = true;
          # pruneTags = true;
          all = true;
        };
        commit.verbose = true;
        pull.enabled = true;
        rerere = {
          enabled = true;
          autoupdate = true;
        };
        rebase = {
          autoSquash = true;
          autoStash = true;
          updateRefs = true;
        };
        branch.sort = "-committerdate";
        tag.sort = "version:refname";
        init.defaultBranch = "master";
        help.autocorrect = "prompt";
      };
    };

    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        navigate = true;
        light = false;
        lineNumbers = true;
        side-by-side = true;
      };
    };

    jujutsu = {
      enable = true;
      settings = {
        user = {
          name = "James Trew";
          email = "j.trew10@gmail.com";
        };
        aliases = {
          log-recent = [
            "log"
            "-r"
            "default() & recent()"
          ];
          log-m = [
            "log"
            "-r"
            "trunk() | trunk()..@"
          ];
          tug = [
            "bookmark"
            "move"
            "--from"
            "heads(::@ & bookmarks())"
            "--to"
            "closest_pushable(@)"
          ];
        };
        revset-aliases = {
          "closest_pushable(to)" = ''
            heads(::to & mutable() & ~description(exact:"") & (~empty() | merges()))
          '';
          "default()" = ''
            coalesce(trunk(),root())::present(@) | ancestors(visible_heads() & recent(), 5)
          '';
          "recent()" = ''
            committer_date(after:"1 month ago")
          '';
        };
        ui = {
          pager = ":builtin";
          streampager.interface = "quit-if-one-page";
          default-command = "st";
          conflict-marker-style = "git";
        };
      };
    };

    gh = {
      enable = true;
      settings = {
        browser = browserCmd;
      };
      extensions = [
        pkgs.gh-dash
      ];
    };

    fzf = {
      enable = true;
      defaultCommand = "fd -td";
      historyWidget.command = "";
    };

  };

}
