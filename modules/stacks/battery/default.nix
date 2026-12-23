{
  lib,
  config,
  username,
  ...
}:
let
  cfg = config.stacks.battery;
in
{
  # What happens as the battery runs down: a notification at lowPercent, then
  # suspend at actionPercent. Other power settings (profiles, lid, etc.)
  # belong in their own modules.
  options.stacks.battery = {
    enable = lib.mkEnableOption "low-battery notification and suspend, via upower";

    lowPercent = lib.mkOption {
      type = lib.types.ints.between 1 99;
      default = 10;
      description = "Charge at which upower reports Low and the notification pops up.";
    };

    criticalPercent = lib.mkOption {
      type = lib.types.ints.between 1 99;
      default = 7;
      description = "Charge at which upower reports Critical. Nothing acts on it here, but upower needs it between low and action.";
    };

    actionPercent = lib.mkOption {
      type = lib.types.ints.between 1 99;
      default = 5;
      description = "Charge at which upower suspends.";
    };
  };

  config = lib.mkIf cfg.enable {
    # upower silently falls back to its defaults (20/5/2) when these aren't
    # strictly descending, so catch that at build time instead.
    assertions = [
      {
        assertion = cfg.lowPercent > cfg.criticalPercent && cfg.criticalPercent > cfg.actionPercent;
        message = "stacks.battery: need lowPercent > criticalPercent > actionPercent, got ${toString cfg.lowPercent} / ${toString cfg.criticalPercent} / ${toString cfg.actionPercent}. upower would ignore these.";
      }
    ];

    # Suspend is "risky" because it still drains the battery, but it buys a
    # few hours to plug in. Also keeps charge history.
    services.upower = {
      enable = true;
      criticalPowerAction = "Suspend";
      allowRiskyCriticalPowerAction = true;
      percentageLow = cfg.lowPercent;
      percentageCritical = cfg.criticalPercent;
      percentageAction = cfg.actionPercent;
    };

    # upower reads UPower.conf only at startup, and its unit doesn't reference
    # the file, so a rebuild wouldn't restart it on its own.
    systemd.services.upower.restartTriggers = [
      config.environment.etc."UPower/UPower.conf".source
    ];

    # The notification reads upower's WarningLevel, so it follows lowPercent.
    home-manager.users.${username}.home.battery-notify.enable = true;
  };
}
