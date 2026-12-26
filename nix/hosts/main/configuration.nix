# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  pkgs,
  lib,
  ...
}:
let
  defaultShell = pkgs.fish;
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix

    ../../modules/sys/default.nix
    ../../modules/sys/nixos-common.nix
    ../../modules/sys/android.nix
    ../../modules/sys/gaming.nix
    ../../modules/sys/qtile.nix
    ../../modules/sys/hyprland.nix
    ../../modules/sys/office.nix
    ../../modules/sys/video.nix
    ../../modules/sys/sops.nix
    ../../modules/sys/spacemouse.nix
    ../../modules/sys/hex.nix
  ];

  # my modules
  android.enable = true;
  qtile.enable = false;
  hyprland.enable = true;
  office.enable = true;
  video.enable = true;
  gaming.enable = true;
  services.nordvpn.enable = true;
  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=jt" ];
  };
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 7297 ]; # Rex

  # Tailscale's priority 5210 rule sends its own connections to the main
  # table, where NordVPN blocks them. Prefer NordLynx's table while it has
  # a route. An empty table falls through to Tailscale's usual rules.
  systemd.services.tailscale-nordvpn-routing = {
    description = "Route Tailscale transport through NordVPN when connected";
    wantedBy = [ "multi-user.target" ];
    before = [ "tailscaled.service" ];
    path = [ pkgs.iproute2 ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      if ! ip -4 rule show pref 5200 | grep -Fq 'fwmark 0x80000/0xff0000 lookup 205'; then
        ip -4 rule add pref 5200 fwmark 0x80000/0xff0000 lookup 205
      fi
    '';
    preStop = ''
      ip -4 rule del pref 5200 fwmark 0x80000/0xff0000 lookup 205
    '';
  };

  hex.enable = true;
  spacemouse = {
    enable = true;
    websocket = {
      enable = true;
    };
    browse = {
      enable = true;
    };
  };
  defaultShell = defaultShell;

  # Bootloader.
  boot.loader.systemd-boot.enable = lib.mkForce false; # replaced by lanzaboote
  boot.loader.efi.canTouchEfiVariables = true;
  boot.tmp.cleanOnBoot = true;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    configurationLimit = 10;
  };
  # boot.kernelModules = [ "fuse "];

  networking = {
    hostName = "nixos"; # Define your hostname.
    hosts = {
      "127.69.69.69" = [
        "gitlab.local"
        "forgejo.local"
        "keycloak.local"
      ];
    };
  };
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Toronto";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_CA.UTF-8";
    # enabling en/jp inputs
    inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5.addons = [ pkgs.fcitx5-mozc ];
    };
  };

  services.xserver = {
    enable = true;

    # Configure keymap in X11
    xkb = {
      layout = "us";
      variant = "";
    };
  };

  services.displayManager = {
    defaultSession = "hyprland";
    gdm.enable = true;
  };

  # Define a user account. Don't forget to set a password with 'passwd'.
  users.users.jt = {
    isNormalUser = true;
    description = "James Trew";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "dialout"
      "input"
      "nordvpn"
    ];
    packages = [ ];
    shell = defaultShell;
  };

  environment.localBinInPath = true;

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      jetbrains-mono
      nerd-fonts.jetbrains-mono

      # japanese "Source Han Sans"
      source-han-sans
    ];

    fontconfig = {
      defaultFonts = {
        # "DejaVu *" looks to be the nixos default
        # setting "Source Han Sans" as fallback for japanese
        serif = [
          "DejaVu Serif"
          "Source Han Sans"
        ];
        sansSerif = [
          "DejaVu Sans"
          "Source Han Sans"
        ];
        monospace = [
          "JetBrains Mono"
          "Source Han Sans"
        ];
      };
    };
  };

  environment.systemPackages = with pkgs; [
    sbctl # Secure Boot key management
    man-pages
    man-pages-posix
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  programs = {
    zsh.enable = true;
    fish.enable = true;
    dconf.enable = true;
    nix-ld.enable = true;
  };

  virtualisation.docker.enable = true;

  # List services that you want to enable:
  services = {
    devmon.enable = true;
    gvfs.enable = true;
    udisks2.enable = true;
    input-remapper.enable = true; # mapping mouse buttons
    geoclue2.enable = true; # geolocation
    flatpak.enable = true;
  };

  fileSystems = {
    "/mnt/moreswag" = {
      device = "/dev/disk/by-uuid/F8A8E424A8E3DEDE";
      fsType = "ntfs";
      options = [ "defaults" ];
    };
  };

  systemd.services.flatpak-repo = {
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    '';
  };

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      common = {
        default = [
          "gtk"
        ];
      };
    };
  };

  documentation.man.cache.enable = false; # fish forces true, override for speed

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # NordVPN's kill-switch drops non-VPN packets; loose reverse-path filtering
  # is required for connections to work with the firewall enabled.
  networking.firewall.checkReversePath = "loose";

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?
}
