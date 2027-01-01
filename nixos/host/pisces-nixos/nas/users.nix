let
  fromGrp = grp: {
    groups = [ grp ];
    quotaBytes = null;
  };

  newGrp = {
    quotaBytes = null;
  };
in
{
  users = {
    test-alice = {
      groups = [ "test-group" ];
      quotaBytes = null;
    };

    test-bob = {
      groups = [ "test-group" ];
      quotaBytes = null;
    };

    "jiankun.su" = {
      groups = [ "su.family" ];
      quotaBytes = null;
      sshPublicKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHCIn3YN988UNnta8NregZYgj6yFbY9HS2pUxh63m+Cq misaka10987 2025-2030"
      ];
    };

    "yongkang.su" = fromGrp "su.family";
    "suying.lu" = fromGrp "su.family";
    "xiang.xiang" = fromGrp "xiang.family";
    "leyuan.xiang" = fromGrp "xiang.family";
    "liqian.huang" = fromGrp "xiang.family";
  };

  groups = {
    test-group = {
      quotaBytes = null;
    };

    "su.family" = newGrp;
    "xiang.family" = newGrp;
  };
}
