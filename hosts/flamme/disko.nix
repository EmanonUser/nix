{...}: {
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/sda";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1024M";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = ["fmask=0077" "dmask=0077"];
          };
        };
        persist = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/persist";
            mountOptions = ["noatime"];
          };
        };
      };
    };
  };

  # /nix lives on its own 50GiB block volume (attached in flamme.tf) so it can
  # be wiped and reinstalled independently of /persist.
  disko.devices.disk.nixdata = {
    type = "disk";
    device = "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_incus_nix";
    content = {
      type = "gpt";
      partitions.nix = {
        size = "100%";
        content = {
          type = "filesystem";
          format = "ext4";
          mountpoint = "/nix";
          mountOptions = ["noatime"];
        };
      };
    };
  };
}
