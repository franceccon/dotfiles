{ config, pkgs, lib, ... }:
with lib;
let
  cfg = config.fra.programs.nushell;
in
{
  options.fra.programs.nushell.enable = mkEnableOption "nushell";

  config = mkIf cfg.enable {
    programs.nushell = {
      enable = true;
      loadSessionVariables = true;
      settings = {
        show_banner = false;
        history = {
          file_format = "sqlite";
        };
      };
      shellAliases = {
        hu = "ls";
        ha = "ls -a";
        hh = "ls -la";
        ht = "lsd --tree";

        ktl = "kubectl";
      };
    };

    programs.carapace = {
      enable = true;
      enableNushellIntegration = true;
    };

    programs.nix-your-shell = {
      enable = true;
      enableNushellIntegration = true;
    };

    programs.lsd = {
      enable = mkDefault true;
      settings = {
        icons = {
          when = mkDefault "never";
        };
      };
    };
  };
}
