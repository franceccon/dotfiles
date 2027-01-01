{ config, pkgs, lib, ... }:
with lib;
let
  cfg = config.fra.programs.pi;
in
{
  options.fra.programs.pi.enable = mkEnableOption "pi";

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      pi
      pi-roam
    ];

    xdg.configFile."pi/server/default/pi.json".text = builtins.toJSON {
      "$schema" = "https://pi.dev/schemas/pi-roam.schema.json";
      plugins = {
        sources = [
          "npm:@estebanforge/pi-roam-antigravity-provider"
        ];
      };
    };
  };
}
