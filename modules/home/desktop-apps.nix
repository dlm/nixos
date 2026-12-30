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
      pavucontrol
      slack
      zeal
    ];
  };
}
