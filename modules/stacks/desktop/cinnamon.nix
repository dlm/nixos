{
  config,
  lib,
  ...
}:
{
  options.stacks.desktop.cinnamon = {
    enable = lib.mkEnableOption "Cinnamon session (a conventional, full desktop for guests)";
  };

  config = lib.mkIf config.stacks.desktop.cinnamon.enable {
    # the login screen and shared desktop base
    stacks.desktop.enable = true;

    # Cinnamon is built for lightdm + slick-greeter (it's Mint's stack), so
    # it slots in next to the other sessions without a second display manager.
    services.xserver.desktopManager.cinnamon.enable = true;

    # The Cinnamon module turns on gcr's ssh agent, and its extraInit then
    # points SSH_AUTH_SOCK at it in every session, i3 and niri included.
    # Keep the other sessions' ssh setup as it was.
    services.gnome.gcr-ssh-agent.enable = false;
  };
}
