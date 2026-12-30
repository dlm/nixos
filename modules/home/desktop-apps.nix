{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
{
  options = {
    home.desktopApps.enable = lib.mkEnableOption "the windowed apps nothing else depends on";
  };

  config = lib.mkIf config.home.desktopApps.enable {
    home.packages = with pkgs; [
      firefox # a backup browser
      inputs.wavebox.packages.${pkgs.stdenv.hostPlatform.system}.default
      obs-studio
      pavucontrol
      slack
      zeal
      zulip
    ];

    # Flatpak only when nixpkgs has no package, or the app refuses to run
    # once it falls behind upstream (Discord does).
    services.flatpak.packages = [
      "com.discordapp.Discord"
    ];
  };
}
