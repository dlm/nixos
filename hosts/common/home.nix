{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.key-safe.homeManagerModules.secrets
    inputs.nix-flatpak.homeManagerModules.nix-flatpak
    ../../modules/home
  ];

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "dave";
  home.homeDirectory = "/home/dave";
  home.stateVersion = "24.11"; # Please read the comment before changing.

  home.nushell.enable = true;
  home.zsh.enable = true;
  home.neovim.enable = true;
  home.shellTools.enable = true;
  home.launch.enable = true;
  home.desktopApps.enable = true;
  home.git.enable = true;
  home.jj.enable = true;
  home.ai.enable = true;
  home.zathura.enable = true;

  # Here we use mkOutofStoreSymlink so that we don't have to
  # rerun home manager on every config update
  home.file = {
    "bin/scripts/".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/bin/scripts";
    # launch wraps the tools we use across projects; linking it onto the
    # PATH lets it run from anywhere
    ".local/bin/launch".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/bin/scripts/launch";
    # Claude Code instructions cascade: user-wide, then per org, then per repo.
    # Link only the file -- ~/.claude also holds Claude Code's own state.
    ".claude/CLAUDE.md".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/claude/CLAUDE.md";
    "repos/dlm/CLAUDE.md".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/claude/orgs/dlm.md";
    # env/claude is a skills-directory plugin, so its skills load as /dlm:<name>
    # and a new one needs only /reload-plugins, not a rebuild.
    ".claude/skills/dlm".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/claude";
  };

  xdg.configFile = {
    "nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/nvim";
    "tmux".source = config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/tmux";
    "kitty".source = config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/kitty";
    "git".source = config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/git";
    # Link only the file -- ~/.config/jj also holds jj's per-repo state.
    "jj/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/jj/config.toml";
    "direnv/direnv.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/direnv/direnv.toml";
  };

  programs.nushell.extraConfig = ''
    source ${config.home.envRepoPath}/nushell/config.nu
  '';

  # Dark mode for GTK3/4 apps and libadwaita (also used by XDG portal for flatpak apps)
  # Catppuccin theme so GTK apps (nm-applet, blueman-manager, etc.) match the
  # frappe palette used in waybar/kitty/rofi/etc.
  gtk = {
    enable = true;
    gtk3.extraConfig.gtk-application-prefer-dark-theme = 1;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = 1;
    theme = {
      name = "catppuccin-frappe-blue-standard";
      package = pkgs.catppuccin-gtk.override {
        accents = [ "blue" ];
        variant = "frappe";
      };
    };
    gtk4.theme = config.gtk.theme;
  };

  # services.blueman.enable (hosts/common/configuration.nix) autostarts
  # blueman-applet for its tray icon. We still want blueman-manager for
  # pairing, just not a tray icon dedicated to it -- this overrides the
  # system-wide autostart entry per the XDG autostart spec.
  xdg.configFile."autostart/blueman.desktop".text = ''
    [Desktop Entry]
    Hidden=true
  '';

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  home.sessionVariables = {
    EDITOR = "nvim";
  };

  nixpkgs.config.allowUnfree = true;

  services.syncthing = {
    enable = true;
    overrideDevices = true;
    overrideFolders = true;
    settings = {
      devices = {
        petrillo.id = "ZD6ISOA-AVKTGWH-OHFRGEZ-6MZNIJT-6PBDXC3-J7M23WX-C6DUHQ6-E2HPPAS";
        zbornak.id = "YPFPMEH-ZJTBKZ3-GJHUEJ2-HCYMQZB-UTV7ZTE-ZOTNSLI-IKHME53-6RBXWQH";
        tanner.id = "DH27P74-WUSNTGM-GGLXCZA-2PWMGES-SLJJ266-CIP2QBC-CMN5NFF-FTLHJQG";
      };
      folders = {
        notes = {
          path = "~/sync/notes";
          devices = [
            "zbornak"
            "petrillo"
            "tanner"
          ];
          versioning = {
            type = "staggered";
            params = {
              cleanInterval = "3600";
              maxAge = "31536000"; # 1 year
            };
          };
        };
      };
    };
  };
}
