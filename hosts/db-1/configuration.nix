{pkgs, ...}: {
  imports = [
    ../../modules/nixos/disko-lvm.nix
    ./hardware-config.nix
  ];

  networking.hostName = "db-1";

  modules.disko-lvm = {
    device = "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_drive-scsi0";
    swapSize = "8G";
  };
  networking.firewall.allowedTCPPorts = [5432];

  services.postgresql = {
    enable = true;
    enableTCPIP = true;
    authentication = pkgs.lib.mkOverride 10 ''
      #type database DBuser auth-method
      local all all trust
      host all all 0.0.0.0/0 md5
      host all all ::/0 md5
    '';
  };

  nix.gc = {
    automatic = true;
    options = "--delete-old";
    dates = "monthly";
  };

  system.stateVersion = "25.05";
}
