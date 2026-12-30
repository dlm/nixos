{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    home.shellTools.enable = lib.mkEnableOption "the command-line tools used outside of any project";
  };

  config = lib.mkIf config.home.shellTools.enable {
    home.packages = with pkgs; [
      bat
      btop
      fd
      figlet
      fzf
      glow
      gum
      jq
      python3
      tmux
      tree
      unzip
      wget
      yazi
    ];
  };
}
