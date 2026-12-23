{
  lib,
  config,
  pkgs,
  ...
}:
let
  # Watch upower's DisplayDevice and pop a critical notification when its
  # WarningLevel reaches Low (3), i.e. its PercentageLow, which stacks.battery
  # sets. upower owns the thresholds, so nothing here duplicates them. Each D-Bus
  # signal only triggers a fresh read of WarningLevel, so we never parse
  # gdbus's output format. WarningLevel drops back to None (1) on AC, which
  # closes the notification; a new discharge can then notify again.
  battery-notify = pkgs.writeShellApplication {
    name = "battery-notify";
    runtimeInputs = with pkgs; [
      glib # gdbus
      libnotify
      systemd # busctl
    ];
    text = ''
      dev=/org/freedesktop/UPower/devices/DisplayDevice
      id=""

      prop() {
        busctl --system get-property org.freedesktop.UPower "$dev" \
          org.freedesktop.UPower.Device "$1" | cut -d' ' -f2
      }

      check() {
        local level
        level=$(prop WarningLevel)
        if [ "$level" -ge 3 ] && [ -z "$id" ]; then
          id=$(notify-send -u critical -p -a battery-notify \
            "Battery low" "$(prop Percentage | cut -d. -f1)% left. Plug in before it suspends.")
        elif [ "$level" -lt 3 ] && [ -n "$id" ]; then
          gdbus call --session --dest org.freedesktop.Notifications \
            --object-path /org/freedesktop/Notifications \
            --method org.freedesktop.Notifications.CloseNotification "$id" >/dev/null
          id=""
        fi
      }

      # The leading echo runs one check at startup, in case the session starts
      # already low; every later line from gdbus is a signal on the device.
      { echo start; gdbus monitor --system --dest org.freedesktop.UPower --object-path "$dev"; } |
        while read -r _; do check; done
    '';
  };
in
{
  options.home.battery-notify.enable = lib.mkEnableOption "low-battery notification from upower";

  config = lib.mkIf config.home.battery-notify.enable {
    systemd.user.services.battery-notify = {
      Unit = {
        Description = "Notify when upower reports low battery";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = lib.getExe battery-notify;
        Restart = "always";
        RestartSec = 5;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
