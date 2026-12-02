{pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/disko-lvm.nix
  ];

  networking.hostName = "blender";

  modules.disko-lvm = {
    device = "/dev/nvme0n1";
    swapSize = "12G";
  };

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      80
      443
      2222
      6443 # k3s: required so that pods can reach the API server (running on port 6443 by default)
    ];
  };

  environment.systemPackages = with pkgs; [
    socat
  ];

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  services.qemuGuest.enable = true;

  fileSystems."/mnt/nas-fun" = {
    device = "home-nas.lan:/volume1/fun";
    fsType = "nfs";
    options = ["x-systemd.automount" "noauto"];
  };

  users.users."nas" = {
    uid = 1024;
    isSystemUser = true;
    group = "users";
  };

  modules.home-manager.enable = true;

  powerManagement.cpuFreqGovernor = "performance";
  boot.binfmt.emulatedSystems = ["aarch64-linux" "armv6l-linux"];
  boot.supportedFilesystems = ["ntfs"];
  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.loader.grub.enable = true;
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.efiInstallAsRemovable = true;

  system.stateVersion = "24.05";
}
