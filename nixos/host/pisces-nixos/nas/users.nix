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
  };

  groups = {
    test-group = {
      quotaBytes = null;
    };
  };
}
