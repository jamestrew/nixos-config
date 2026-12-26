{
  config,
  pkgs,
  ...
}:
let
  cursor = {
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 22;
  };

  link = config.lib.file.mkOutOfStoreSymlink;
  dots = "${config.home.homeDirectory}/nixos-config/dots";

  flameshot-cursor =
    pkgs.runCommandCC "flameshot-cursor"
      {
        nativeBuildInputs = [
          pkgs.pkg-config
          pkgs.qt6.wrapQtAppsHook
        ];
        buildInputs = [
          pkgs.qt6.qtbase
          pkgs.qt6.qtwayland
        ];
      }
      ''
        mkdir -p "$out/bin"
        $CXX -std=c++17 -Wall -Wextra ${./flameshot-cursor.cpp} \
          -o "$out/bin/flameshot-cursor" $(pkg-config --cflags --libs Qt6Gui)
        bash ${./flameshot-cursor.test.sh} "$out/bin/flameshot-cursor"
        wrapQtApp "$out/bin/flameshot-cursor" \
          --set-default QT_QPA_PLATFORM wayland \
          --prefix PATH : ${
            pkgs.lib.makeBinPath [
              pkgs.hyprland
              config.services.flameshot.package
            ]
          }
      '';

in
{
  services.rex = {
    enable = true;
    extraListen = [ "tailnet://:7297" ];
  };
  programs.rex.sshGuard = false; # SSH config is managed outside Home Manager.

  obsidian.enable = true;
  vscode.enable = true;

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "jt";
  home.homeDirectory = "/home/jt";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    flameshot-cursor

    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
    ".config/quickshell".source = link "${dots}/quickshell";
    ".config/hypr".source = link "${dots}/hypr";
    ".config/wofi".source = ../../../dots/wofi;
    ".config/swaync".source = ../../../dots/swaync;
    ".config/zathura".source = ../../../dots/zathura;
    # ".config/qtile".source = link "${dots}/qtile";
    # ".config/picom".source = ../../../dots/picom;
    # ".config/rofi".source = ../../../dots/rofi;

  };

  gtk = {
    enable = true;
    cursorTheme = cursor;
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  home.pointerCursor = {
    enable = true;
    x11.enable = true;
    gtk.enable = true;
    inherit (cursor) name package size;
  };

  services.flameshot = {
    enable = true;
    settings.General = {
      autoCloseIdleDaemon = false;
      contrastOpacity = 188;
      disabledTrayIcon = false;
      drawColor = "#800000";
      savePath = "/home/jt/Downloads";
      startupLaunch = true;
      uiColor = "#1e5a7c";
      useJpgForClipboard = true;
    };
  };

}
