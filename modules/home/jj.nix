{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    home.jj.enable = lib.mkEnableOption "jj (jujutsu)";
  };

  config = lib.mkIf config.home.jj.enable {
    home.packages = with pkgs; [
      jujutsu # pyrepos needs it for the repos listed with jj(...)
    ];
  };
}
