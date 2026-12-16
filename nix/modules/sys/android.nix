{
  config,
  lib,
  pkgs,
  ...
}:
let
  androidSdk =
    (pkgs.androidenv.composeAndroidPackages {
      platformVersions = [ "35" ];
      includeEmulator = true;
      includeSystemImages = true;
      systemImageTypes = [ "google_apis_playstore" ];
      abiVersions = [ "x86_64" ];
    }).androidsdk;

  # T3 Code looks up avdmanager under latest, while Nixpkgs uses a versioned directory.
  sdk = androidSdk.overrideAttrs (old: {
    postFixup = (old.postFixup or "") + ''
      tools="$out/libexec/android-sdk/cmdline-tools"
      if [ ! -e "$tools/latest" ]; then
        ln -sr "$(dirname "$(realpath "$out/bin/avdmanager")")/.." "$tools/latest"
      fi
      test -x "$tools/latest/bin/avdmanager"
    '';
  });
in
{
  options.android.enable = lib.mkEnableOption "Android SDK and emulator";

  config = lib.mkIf config.android.enable {
    nixpkgs.config.android_sdk.accept_license = true;
    environment.systemPackages = [ sdk ];
    environment.sessionVariables.ANDROID_HOME = "${sdk}/libexec/android-sdk";
  };
}
