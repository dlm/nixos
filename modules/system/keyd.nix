{ lib, config, ... }:
let
  cfg = config.hardware.keyboard;
in
{
  options.hardware.keyboard.laptop-remap.enable =
    lib.mkEnableOption "keyd-based keyboard remapping for the built-in laptop keyboard (alt/meta swap, caps tap-hold)";

  options.hardware.keyboard.voyager-remap.enable =
    lib.mkEnableOption "keyd-based shift+backspace -> delete on the ZSA Voyager (Oryx can't express it)";

  config = lib.mkMerge [
    (lib.mkIf cfg.laptop-remap.enable {
      services.keyd = {
        enable = true;
        keyboards.builtin = {
          ids = [ "0001:0001" ];
          settings.main = {
            leftalt = "leftmeta";
            leftmeta = "leftalt";
            rightalt = "rightmeta";
            rightmeta = "rightalt";
            capslock = "overload(control, esc)";
            tab = "overload(alt, tab)";
          };
        };
      };
    })

    # The Voyager's layout itself lives in Oryx, not in this repo:
    # https://configure.zsa.io/voyager/layouts/LzRPy/latest/0
    # Compile and download it there, then flash the .bin with Keymapp.
    (lib.mkIf cfg.voyager-remap.enable {
      services.keyd = {
        enable = true;
        keyboards.voyager = {
          ids = [ "3297:1977" ];
          # keys bound in a modifier layer are emitted without that layer's
          # modifier, so this sends a bare delete (like the 360's mod-morph),
          # not shift+delete (cut / skip-the-trash in some apps).
          settings.shift.backspace = "delete";
        };
      };
    })
  ];
}
