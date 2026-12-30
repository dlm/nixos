{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    home.launch.enable = lib.mkEnableOption "the apps env/bin/scripts/launch opens";
  };

  # launch maps concepts (terminal, webapp, ...) to apps, so swapping an app
  # means changing launch and this list together. The i3-only subcommands
  # (rofi, clipmenu, scrot) get their tools from stacks.desktop.i3.
  config = lib.mkIf config.home.launch.enable {
    home.packages = with pkgs; [
      kitty # terminal
      google-chrome # webapp
    ];

    services.flatpak.packages = [
      "app.zen_browser.zen" # browser, not in nixpkgs
    ];
  };
}
