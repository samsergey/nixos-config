{ lib, ... }:

{
	imports = [
	  ./hardware-configuration.nix
	];

	nixpkgs.hostPlatform = "x86_64-linux";
	networking.hostName = "minipc";
	time.timeZone = "Asia/Kamchatka";

  programs.dconf.enable = true;
  
	boot.loader = { 
		efi.efiSysMountPoint = "/efi"; 
		systemd-boot.xbootldrMountPoint = "/boot";		
	};

	swapDevices = [{
		device = "/var/lib/swapfile";
		size = 16*1024;
	}];

  
  
	system.stateVersion = lib.mkForce "26.11";

}

