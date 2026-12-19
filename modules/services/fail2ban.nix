# Bans addresses that repeatedly fail to log in over SSH. Web services are not
# covered: behind Cloudflare, nginx sees Cloudflare's address, not the client's.
{
  config,
  lib,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    types
    ;

  cfg = config.nixlab.services.fail2ban;
in
{
  options.nixlab.services.fail2ban = {
    enable = mkEnableOption "Fail2ban for SSH";

    ignoreIP = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "10.77.0.0/24" ];
      description = "Addresses or CIDR ranges that are never banned, besides localhost.";
    };
  };

  config = mkIf cfg.enable {
    services.fail2ban = {
      enable = true;
      inherit (cfg) ignoreIP;

      maxretry = 5;
      bantime = "1h";
      bantime-increment = {
        enable = true;
        maxtime = "1w";
      };

      # Counts failed key logins to existing accounts, which the default mode ignores.
      jails.sshd.settings.mode = "aggressive";
    };
  };
}
