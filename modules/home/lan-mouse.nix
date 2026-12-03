{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  lan-mouse = inputs.lan-mouse.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  options.home.lan-mouse.enable = lib.mkEnableOption "lan-mouse keyboard/mouse sharing";

  config = lib.mkIf config.home.lan-mouse.enable {
    home.packages = [ lan-mouse ];

    # Run the daemon with the graphical session; the GUI attaches to it when opened.
    systemd.user.services.lan-mouse = {
      Unit = {
        Description = "Lan Mouse keyboard/mouse sharing";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${lib.getExe lan-mouse} daemon";
        Restart = "on-failure";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
