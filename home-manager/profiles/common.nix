{ pkgs, flake-self, nur, agenix, ... }:
let
  editor = "nvim";
in
{
  nixpkgs = {
    config.allowUnfree = true;
    overlays = [
      flake-self.overlays.default
      nur.overlays.default
      agenix.overlays.default
    ];
  };

  fra.programs.bash.enable = true;
  fra.programs.nushell.enable = true;
  fra.programs.pi.enable = true;

  # include man pages
  manual.manpages.enable = true;

  systemd.user.sessionVariables = {
    EDITOR = editor;
    MADNESS_ALLOW_LDD = "1";
    PAGER = "less -FRX";
    DIFFPROG = "zeditor -n -w --diff";
    NIX_SHELL_PRESERVE_PROMPT = "1";
  };

  home = {
    packages = [
      pkgs.agenix
      pkgs.antigravity-cli
      pkgs.htop
      pkgs.opencode2
      pkgs.pciutils
      pkgs.unzip
    ];

    stateVersion = "22.05";
  };
}
