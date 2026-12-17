{ config, pkgs, ... }:

let
  emacsBuild = import ../modules/emacs.nix { inherit pkgs; };
  
  flclashx = pkgs.callPackage ../pkgs/flclashx/flclashx.nix {};
in
{
  # imports = [
  #   ../modules/emacs.nix
  # ];

  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
    };

    supportedFilesystems = [ "cifs" ];
  };

  hardware = {
    graphics.enable = true;
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      package = pkgs.bluez;
    };
  };

  powerManagement.enable = true;

  networking = {
    networkmanager = {
      enable = true;
      wifi.backend = "wpa_supplicant";
    };
  };

  networking.firewall.checkReversePath = false;

  i18n.defaultLocale = "ru_RU.UTF-8";
  console = {
     font = "cyr-sun16";
     keyMap = "ruwin_alt_sh-UTF-8";
  };

  time = {
    timeZone = "Europe/Moscow";
    hardwareClockInLocalTime = true;
  };

  services = {
    blueman.enable = true;

    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "suspend";
    };

    upower.enable = false;
    dwm-status.settings.order = ["backlight" "battery"];

    libinput.enable = true;
    displayManager = {
      defaultSession = "none+i3";
      autoLogin = {
        enable = true;
        user = "sergey";
      };
    };

    xserver = {
      enable = true;
      autorun = true;
      windowManager.i3.enable = true;
      displayManager.lightdm.enable = true;
      xkb = {
        model = "Microsoft";
        options = "grp:caps_toggle,grp_led:caps";
        layout = "us,ru";
      };
      xautolock.time = 10000;
    };

    gvfs.enable = true;
    printing = {
      enable = true;
      drivers = with pkgs; [ hplip pkgs.gutenprint ];
      browsing = true;
      browsedConf = ''
BrowseDNSSDSubTypes _cups,_print
BrowseLocalProtocols all
BrowseRemoteProtocols all
CreateIPPPrinterQueues All
'';
    };
    avahi.enable = true;
    avahi.nssmdns4 = true;

    tlp = {
      enable = true;
      settings = {
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        CPU_MIN_PERF_ON_AC = 0;
        CPU_MAX_PERF_ON_AC = 100;
        CPU_MIN_PERF_ON_BAT = 0;
        CPU_MAX_PERF_ON_BAT = 20;
        START_CHARGE_THRESH_BAT0 = 40;
        STOP_CHARGE_THRESH_BAT0 = 80;
      };
    };
  };

  programs = {
    fish={
      enable = true;
      shellInit = ''
      fish_add_path /nix/var/nix/profiles/per-user/sergey/profile/bin
      '';
    };
    nix-ld.enable = true;
  };
  
  fonts = {
    packages = with pkgs; [
      source-code-pro
      source-sans-pro
      source-serif-pro
    ];
    fontconfig = {
      defaultFonts = {
        serif = [ "Source Serif Pro" "DejaVu Serif" ];
        sansSerif = [ "Noto Sans" "DejaVu Sans" ];
        monospace = [ "Source Code Pro" ];
      };
    };
  };

  environment.systemPackages =
    [ emacsBuild.system ]
    ++ (with pkgs; [
      acpi
      btop
      cifs-utils
      fish
      git
      home-manager
      htop
      p7zip
      unrar
      unzip
      usbutils

      xfconf
      xfce4-panel
      xfce4-power-manager
      xfce4-settings
      xfwm4-themes

      freeglut
      libGL
      libGLU
      mesa
      zlib
      zlib.dev
      flclashx
    ]);

  security.wrappers.flclashx = {
    source = "${flclashx}/bin/flclashx";
    owner = "root";
    group = "root";
    capabilities = "cap_net_admin,cap_net_raw+ep";
  };

  nixpkgs = {
    config = {
      allowBroken = true;
      allowUnfree = true;
      permittedInsecurePackages = [ "openssl-1.1.1w" ];
    };
  };

  users.users.sergey = {
    isNormalUser = true;
    home = "/home/sergey";
    extraGroups = [ "wheel" "networkmanager" "sys" "lp" ];
    shell = "/run/current-system/sw/bin/fish";
  };

  system.stateVersion = "21.11";
  system.nixos.label = "stable-26.05-tuxedo";
}
