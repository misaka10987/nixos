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

    "jiankun.su" = fromGrp "su.family";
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
