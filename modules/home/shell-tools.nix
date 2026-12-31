{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
let
  pyrepos = inputs.pyrepos.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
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
      pyrepos # clones, updates and checks the repos listed in ~/repos/repos.py
      tmux
      tree
      unzip
      wget
      yazi
    ];
  };
}
