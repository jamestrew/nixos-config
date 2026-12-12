{
  config,
  lib,
  pkgs,
  ...
}:

let
  hex = pkgs.stdenv.mkDerivation (finalAttrs: {
    pname = "anomaly-hex";
    version = "3.8.0";

    src = pkgs.fetchurl {
      url = "https://github.com/anomalyco/hex/releases/download/v${finalAttrs.version}/hex-${finalAttrs.version}-linux-x64";
      hash = "sha256-bJDlHWFDQCxOXJmj/EBaOzlD9hH+8oVm0aIW0wpz2ug=";
    };
    dontUnpack = true;

    nativeBuildInputs = with pkgs; [
      autoPatchelfHook
      autoAddDriverRunpath
      copyDesktopItems
      makeWrapper
    ];
    buildInputs = with pkgs; [
      alsa-lib
      libxkbcommon
      openssl
      stdenv.cc.cc.lib
      vulkan-loader
    ];

    desktopItems = [
      (pkgs.makeDesktopItem {
        name = "anomaly.hex";
        desktopName = "Hex";
        comment = "Local voice dictation";
        exec = "hex";
        startupWMClass = "anomaly.hex";
        categories = [
          "Utility"
          "Accessibility"
        ];
      })
    ];

    installPhase = ''
      runHook preInstall
      install -Dm755 "$src" "$out/bin/hex"
      wrapProgram "$out/bin/hex" \
        --prefix PATH : ${
          lib.makeBinPath (
            with pkgs;
            [
              curl
              ffmpeg-headless
              wl-clipboard
              wtype
            ]
          )
        } \
        --prefix LD_LIBRARY_PATH : ${
          lib.makeLibraryPath (
            with pkgs;
            [
              fontconfig
              libva
              libx11
              libxcb
              libxcursor
              libxi
              pipewire
              wayland
            ]
          )
        } \
        --set ALSA_PLUGIN_DIR "${pkgs.pipewire}/lib/alsa-lib"
      runHook postInstall
    '';

    meta = {
      description = "Local-first voice dictation";
      homepage = "https://anoma.ly/hex/";
      license = lib.licenses.mit;
      mainProgram = "hex";
      platforms = [ "x86_64-linux" ];
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    };
  });
in
{
  options.hex.enable = lib.mkEnableOption "Hex voice dictation";

  config = lib.mkIf config.hex.enable {
    environment.systemPackages = [ hex ];
  };
}
