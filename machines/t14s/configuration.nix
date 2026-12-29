# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, lib, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  fra.desktop = {
    enable = true;
    hostname = "t14s";
  };

  # Bootloader.
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      #   efi.efiSysMountPoint = "/boot/efi";
    };
    kernelPackages = pkgs.linuxPackages;
    kernelModules = [
      "acpi_call"
    ];
    kernelParams = [
      "acpi_backlight=native"
      "mem_sleep_default=deep"
    ];
    extraModulePackages = with config.boot.kernelPackages; [
      acpi_call
    ];
    kernel.sysctl = {
      "kernel.perf_event_paranoid" = -1;
      "kernel.kptr_restrict" = 0;
    };
  };

  # Use dhcp.
  networking.interfaces.wlp1s0.useDHCP = true;

  # Enable networking
  networking = {
    networkmanager.enable = true;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "dvorak";
    options = "ctrl:swapcaps,altwin:swap_alt_win";
  };

  # Setup trackpoint.
  hardware.trackpoint.enable = true;
  hardware.trackpoint.emulateWheel = true;
  hardware.trackpoint.sensitivity = 200;
  hardware.trackpoint.speed = 255;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  hardware.amdgpu = {
    opencl.enable = true;
  };

  # Workaround for linux-firmware 20261224 regression breaking QCNFA765 (WCN6855 hw2.1)
  # MHI power-up (-110). Pin WCN6855 firmware back to 20261124.
  hardware.firmware = lib.mkBefore [
    (pkgs.runCommand "ath11k-wcn6855-firmware-20261124" { } ''
      mkdir -p $out/lib/firmware/ath11k/WCN6855/hw2.0/nfa765
      mkdir -p $out/lib/firmware/ath11k/WCN6855/hw2.1/nfa765

      cp ${pkgs.fetchurl {
        url = "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/20261124/ath11k/WCN6855/hw2.0/amss.bin";
        hash = "sha256-4Ssj3cS40tKhCmUaXW/c0A9g/K6ITSz12tF2JyEfzf0=";
      }} $out/lib/firmware/ath11k/WCN6855/hw2.0/amss.bin

      cp ${pkgs.fetchurl {
        url = "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/20261124/ath11k/WCN6855/hw2.0/board-2.bin";
        hash = "sha256-OpLeWFCe4T1BckGmsXvkRvo7D6k4xMvYSSsb4lrg9Kc=";
      }} $out/lib/firmware/ath11k/WCN6855/hw2.0/board-2.bin

      cp ${pkgs.fetchurl {
        url = "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/20261124/ath11k/QCA6698AQ/hw2.1/amss.bin";
        hash = "sha256-jLXmOHfHz9xQAqfSi8XX99IDaBg+b5OxLJd7/QNRx7c=";
      }} $out/lib/firmware/ath11k/WCN6855/hw2.0/nfa765/amss.bin

      ln -s ../hw2.0/amss.bin $out/lib/firmware/ath11k/WCN6855/hw2.1/amss.bin
      ln -s ../hw2.0/board-2.bin $out/lib/firmware/ath11k/WCN6855/hw2.1/board-2.bin
      ln -s ../../hw2.0/nfa765/amss.bin $out/lib/firmware/ath11k/WCN6855/hw2.1/nfa765/amss.bin
    '')
  ];

  # fingerprint
  services.fprintd = {
    enable = true;
  };

  # needed by fprint
  security.polkit = {
    enable = true;
  };

  # vpn
  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };

  networking.nameservers = [
    "1.1.1.1#one.one.one.one"
    "1.0.0.1#one.one.one.one"
  ];

  services.resolved = {
    enable = true;
    settings = {
      Resolve = {
        FallbackDNS = [ "1.1.1.1#one.one.one.one" "1.0.0.1#one.one.one.one" ];
      };
    };
  };

  programs.steam.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.11"; # Did you read the comment?

}
