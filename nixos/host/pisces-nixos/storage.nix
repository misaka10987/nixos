{
  fileSystems."/mnt/data/nas" = {
    device = "/dev/disk/by-uuid/fe0472b9-9d19-4e58-b00f-1f008b6d84f3";
    fsType = "btrfs";
    options = [
      "subvol=@nas"
      "noatime"
      "compress=zstd"
      "nofail"
    ];
  };
}
