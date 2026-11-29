{ ... }:
{
  flake.modules.nixos.denshi = {
    disko.devices.disk = {
      nvme = {
        device = "/dev/disk/by-id/nvme-WDC_PC_SN720_SDAPNTW-256G-1006_185270800390";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              priority = 1;
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            root = {
              size = "100%";
              type = "8300";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };

      hdd = {
        device = "/dev/disk/by-id/ata-HGST_HTS725050A7E630_RCF50ACF0E2WLN";
        type = "disk";
        content = {
          type = "gpt";
          partitions.data = {
            size = "100%";
            type = "8300";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/srv";
              mountOptions = [ "noatime" ];
            };
          };
        };
      };
    };
  };
}
