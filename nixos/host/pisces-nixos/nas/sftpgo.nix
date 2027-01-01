{
  config,
  pkgs,
  lib,
  ...
}:

let
  HOME = config.home.homeDirectory;
  state-dir = "${HOME}/server/sftpgo";
  data-dir = "${HOME}/server/data";

  json = pkgs.formats.json { };

  # Users and groups
  inherit (import ./users.nix) users groups;

  usernames = builtins.attrNames users;
  groupnames = builtins.attrNames groups;

  shared-dirs = [ "public" ] ++ groupnames;
  directories = usernames ++ shared-dirs;

  # SFTPGo data provider initialization
  mkFolder = name: {
    inherit name;
    mapped_path = "${data-dir}/${name}";
  };

  mkMount =
    name:
    (mkFolder name)
    // {
      virtual_path = "/${name}";
      quota_size = 0;
      quota_files = 0;
    };

  sftpgo-data = {
    version = 16;

    folders = map mkFolder shared-dirs;

    users = lib.mapAttrsToList (username: user: {
      inherit username;

      status = 1;
      password = "";
      public_keys = user.sshPublicKeys or [ ];

      home_dir = "${data-dir}/${username}";

      permissions."/" = [ "*" ];

      virtual_folders = map mkMount ([ "public" ] ++ (user.groups or [ ]));
    }) users;
  };

  sftpgo-config = {
    data_provider = {
      driver = "sqlite";
      name = "${state-dir}/sftpgo.db";
      users_base_dir = data-dir;
      track_quota = 1;
    };

    sftpd.bindings = [
      { port = 13022; }
    ];

    httpd = {
      bindings = [
        { port = 8080; }
      ];

      web_root = "/dashboard";

      templates_path = "${pkgs.sftpgo}/share/sftpgo/templates";
      static_files_path = "${pkgs.sftpgo}/share/sftpgo/static";
      openapi_path = "${pkgs.sftpgo}/share/sftpgo/openapi";
    };

    webdavd.bindings = [
      {
        port = 8081;
        prefix = "/webdav";
      }
    ];

    ftpd.bindings = [
      { port = 0; }
    ];

    smtp.templates_path = "${pkgs.sftpgo}/share/sftpgo/templates";
  };

in

# Users and groups must have distinct directory names.
assert lib.intersectLists usernames groupnames == [ ];
assert !(builtins.elem "public" (usernames ++ groupnames));

# Validate directory names.
assert lib.all (name: builtins.match "[a-z_][a-z0-9_.-]*" name != null) (usernames ++ groupnames);

# All referenced groups must exist.
assert lib.all (user: lib.all (group: builtins.hasAttr group groups) (user.groups or [ ])) (
  builtins.attrValues users
);

{
  home.stateVersion = "25.11";

  imports = [ ];

  home.packages = [ pkgs.sftpgo ];

  home.file = {
    "${state-dir}/sftpgo.json".source = json.generate "sftpgo.json" sftpgo-config;

    "${state-dir}/users.json".source = json.generate "sftpgo-users.json" sftpgo-data;

    "${state-dir}/reset-user" = {
      source = ./reset-sftpgo.sh;
      executable = true;
    };
  };

  systemd.user.services.sftpgo = {
    Unit = {
      Description = "SFTPGo File Server";
    };

    Service = {
      Type = "simple";

      WorkingDirectory = state-dir;

      ExecStartPre = [
        "${pkgs.runtimeShell} -c 'test \"${data-dir}\" -ef /mnt/data/nas/data || ${pkgs.coreutils}/bin/ln -sT /mnt/data/nas/data \"${data-dir}\"'"

        "${pkgs.coreutils}/bin/test -w ${data-dir}"

        "${pkgs.coreutils}/bin/mkdir -p ${
          lib.escapeShellArgs (map (name: "${data-dir}/${name}") directories)
        }"
      ];

      ExecStart = ''
        ${pkgs.sftpgo}/bin/sftpgo serve \
          --config-dir ${state-dir} \
          --config-file sftpgo.json \
          --loaddata-from ${state-dir}/users.json \
          --loaddata-mode 1 \
          --log-file-path ""
      '';

      Restart = "on-failure";
      RestartSec = "5s";
      UMask = "0077";
      NoNewPrivileges = true;

      # for home-manager switch module reload detection
      Environment = [
        "SFTPGO_CONFIG_REVISION=${
          builtins.hashString "sha256" (
            builtins.toJSON {
              inherit sftpgo-config sftpgo-data;
            }
          )
        }"
      ];
    };

    Install.WantedBy = [ "default.target" ];
  };
}
