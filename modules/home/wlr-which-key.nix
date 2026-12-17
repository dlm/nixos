{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.home.wlr-which-key.enable = lib.mkEnableOption "wlr-which-key quick launcher";

  config = lib.mkIf config.home.wlr-which-key.enable {
    home.packages = [ pkgs.wlr-which-key ];
    xdg.configFile."wlr-which-key/config.yaml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.envRepoPath}/wlr-which-key/config.yaml";
  };
}
