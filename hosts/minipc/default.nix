{ lib, ... }:

let
  hostname = "minipc";
  nix-config-path = "/etc/nixos-config#${hostname}";

  restic-repo = "/run/media/sergey/TOSHIBA EXT/restic-minipc";
  restic-home-cmd = "sudo restic -r \"${restic-repo}\"";
in
{
  imports = [
    ./hardware-configuration.nix
  ];

  # ── Архитектура ───────────────────────────────────────────────────────────
  # Задаётся в хосте, а не в flake.nix, чтобы каждый хост объявлял свою
  # архитектуру независимо (позволяет добавить хост с aarch64-linux и т.д.).
  nixpkgs.hostPlatform = "x86_64-linux";

  # ── Имя хоста ─────────────────────────────────────────────────────────────
  networking.hostName = hostname;

  # ── Часовой пояс ──────────────────────────────────────────────────────────
  # Общее поведение аппаратных часов (time.hardwareClockInLocalTime) остаётся
  # в common/default.nix.
  time.timeZone = "Asia/Kamchatka";

  # Двойная загрузка
  boot = {
    loader = {
      # NixOS
      systemd-boot = {
        xbootldrMountPoint = "/boot";
        memtest86.enable = true;
      };
      # Windows 11
      efi.efiSysMountPoint = "/efi";
    };
    
    kernelParams = [
      "intel_idle.max_cstate=1"
      "i915.enable_psr=0"
      "i915.enable_dc=0"
    ];
  };
  
  # SWAP является файлом, ане разделом
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024;
    }
  ];

  programs = {
    fish = {
      shellAbbrs = {
        xr1 = "xrandr --output HDMI-2 --same-as HDMI-1; onemonitor";
        xr2 = "xrandr --output HDMI-2 --left-of HDMI-1; twomonitors";
      };

      shellAliases = {
        restic-home = "${restic-home-cmd}";
        restic-home-update = "${restic-home-cmd} backup /home/sergey --tag updated";
        restic-snapshots = "${restic-home-cmd} snapshots";
        restic-home-restore = "${restic-home-cmd} restore latest ";
      };
    };
  };

  system.stateVersion = lib.mkForce "26.11";
}
