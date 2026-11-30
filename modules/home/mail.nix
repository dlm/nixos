{
  pkgs,
  lib,
  config,
  ...
}:
let
  secrets = config.sops.secrets;
in
{
  options = {
    home.mail.enable = lib.mkEnableOption "enables local mail and calendar";
  };

  config = lib.mkIf config.home.mail.enable {
    sops.secrets = {
      "google/dlm-local-tools/client-id" = { };
      "google/dlm-local-tools/client-secret" = { };
    };

    home.packages = with pkgs; [
      oama
    ];

    xdg.configFile."oama/config.yaml".text = ''
      encryption:
        tag: KEYRING

      services:
        google:
          client_id_cmd: |
            cat ${secrets."google/dlm-local-tools/client-id".path}
          client_secret_cmd: |
            cat ${secrets."google/dlm-local-tools/client-secret".path}
    '';

    programs.mbsync = {
      enable = true;
      # stock mbsync can't sign in to Google; this adds the XOAUTH2 plugin
      package = pkgs.isync.override { withCyrusSaslXoauth2 = true; };
    };

    accounts.email.maildirBasePath = "${config.xdg.dataHome}/mail";

    accounts.email.accounts.gmail = {
      primary = true;
      address = "dmillman@gmail.com";
      realName = "David Millman";
      flavor = "gmail.com";
      passwordCommand = "${pkgs.oama}/bin/oama access dmillman@gmail.com";

      mbsync = {
        enable = true;
        create = "maildir";
        patterns = [
          "INBOX"
          "[Gmail]/Sent Mail"
        ];
        extraConfig.account.AuthMechs = "XOAUTH2";
        extraConfig.channel = {
          Sync = "Pull";
          MaxMessages = 2000;
        };
      };
      notmuch.enable = true;
      aerc = {
        enable = true;
        smtpAuth = "xoauth2";
      };
    };

    programs.notmuch = {
      enable = true;
      # `notmuch new` pulls fresh mail first, then indexes it
      hooks.preNew = "${config.programs.mbsync.package}/bin/mbsync --all";
    };

    programs.aerc = {
      enable = true;
      # home-manager's accounts.conf sits in the world-readable nix store; it
      # holds no credentials since the token comes from oama
      extraConfig.general.unsafe-accounts-conf = true;
      # aerc's stock filters; home-manager doesn't carry over the defaults
      extraConfig.filters = {
        "text/plain" = "colorize";
        "text/calendar" = "calendar";
        "text/html" = "! html";
        "message/delivery-status" = "colorize";
        "message/rfc822" = "colorize";
      };
      extraConfig.ui.styleset-name = "catppuccin";
    };
  };
}
