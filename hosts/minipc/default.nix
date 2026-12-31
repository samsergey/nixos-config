{ inputs, lib, ... }:

let
  hostname = "minipc";
  nix-config-path = "/etc/nixos-config#${hostname}";

  restic-repo = "/run/media/sergey/TOSHIBA EXT/restic-minipc";
  restic-home-cmd = "sudo restic -r \"${restic-repo}\"";
in
{
	imports = [
	  ./hardware-configuration.nix
    inputs.happ-nix.nixosModules.default
#    inputs.happ-cli.nixosModules.default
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
  boot.loader = {
    # NixOS
		systemd-boot = {
      xbootldrMountPoint = "/boot";
      memtest86.enable = true;
    };
    # Windows 11
    efi.efiSysMountPoint = "/efi";
	};

  # SWAP является файлом, ане разделом
	swapDevices = [{
		device = "/var/lib/swapfile";
		size = 16*1024;
	}];

  programs = {
    fish= {
      shellAliases = {
        nixos-switch = "sudo nixos-rebuild switch --flake ${nix-config-path}";
        nixos-build  = "sudo nixos-rebuild build --flake ${nix-config-path}";
        nixos-test   = "sudo nixos-rebuild test --flake ${nix-config-path}";
        
        restic-home         = "${restic-home-cmd}";
        restic-home-update  = "${restic-home-cmd} backup /home/sergey --tag updated";
        restic-snapshots    = "${restic-home-cmd} snapshots";
        restic-home-restore = "${restic-home-cmd} restore latest ";
      };
    };

    happ = {
      enable = true;
      tunMode.enable = true;
    };
  };

  # services = {
  #   happ-cli = {
  #     enable = true;
  #     mode = "tun";
  #     checkURL = "https://www.gstatic.com/generate_204";
  #     failover = true;        # автоматическое переключение при сбое
  #     autoUpdate = true;      # автоматическое обновление подписок
  #   };
  # };

  system.stateVersion = lib.mkForce "26.11";
}

