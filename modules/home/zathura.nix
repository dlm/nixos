{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    home.zathura.enable = lib.mkEnableOption "zathura as the default pdf viewer";
  };

  config = lib.mkIf config.home.zathura.enable {
    home.packages = [ pkgs.zathura ];

    # Set the default with xdg-mime on every switch rather than owning
    # mimeapps.list, so apps can keep writing their own handlers there. If
    # one claims pdfs, the next switch hands them back to zathura.
    home.activation.pdfViewer = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run ${pkgs.xdg-utils}/bin/xdg-mime default org.pwmt.zathura.desktop application/pdf
    '';
  };
}
