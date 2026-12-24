{
  config,
  ...
}:
{

  xdg.configFile."orbit-gh/config.json".text = builtins.toJSON {
    privateKeyFile = config.sops.secrets.ORBIT_GH_PRIVATE_KEY.path;
  };

  sops = {
    defaultSopsFile = ../../secrets/secrets.json;
    defaultSopsFormat = "json";
    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";

    secrets = {
      hi = { };
      ANTHROPIC_API_KEY = { };
      ORBIT_GH_PRIVATE_KEY = { };
    };
  };

}
