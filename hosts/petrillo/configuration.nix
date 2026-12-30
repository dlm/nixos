{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../common/configuration.nix
  ];

  networking.hostName = "petrillo";

  stacks.desktop.niri.enable = true;
  stacks.desktop.defaultSession = "niri";
  # kept as a fallback session while settling into niri
  stacks.desktop.i3.enable = true;

  # a conventional desktop for friends borrowing the laptop
  stacks.desktop.cinnamon.enable = true;

  services.biv.enable = true;
  services.biv.user = "dave";

  home-manager.users.dave = {
    home.localConfig = {
      kitty = "font_size 10.0";
    };
  };

  services.logind.settings.Login.HandleLidSwitchDocked = "ignore";
  services.hardware.bolt.enable = true;

  nix.settings.secret-key-files = [ "/home/dave/.config/nix/signing-key.sec" ];

  # backups
  stacks.backup = {
    enable = true;
    passwordSecret = "hosts/petrillo/restic-password";
    sshKeySecret = "hosts/petrillo/restic-ssh-key";
    paths = [
      "/home/dave/repos"
      "/home/dave/secrets"
      "/home/dave/sync"
    ];
  };

  system.stateVersion = "24.11";
}
