{
  config,
  lib,
  inputs,
  ...
}: let
  cfg = config.modules.disko-lvm;
in {
  imports = [inputs.disko.nixosModules.disko];

  options.modules.disko-lvm = {
    device = lib.mkOption {type = lib.types.str;};
    swapSize = lib.mkOption {type = lib.types.str;};
  };

  config.disko.devices = {
    disk.disk1 = {
      inherit (cfg) device;
      type = "disk";
      content = {
        type = "gpt";
        partitions = {
          boot = {
            name = "boot";
            size = "1M";
            type = "EF02";
          };
          esp = {
            name = "ESP";
            size = "500M";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
            };
          };
          root = {
            name = "root";
            size = "100%";
            content = {
              type = "lvm_pv";
              vg = "pool";
            };
          };
        };
      };
    };
    lvm_vg.pool = {
      type = "lvm_vg";
      lvs = {
        swap = {
          size = cfg.swapSize;
          content.type = "swap";
        };
        root = {
          size = "100%FREE";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
            mountOptions = ["defaults"];
          };
        };
      };
    };
  };
}
