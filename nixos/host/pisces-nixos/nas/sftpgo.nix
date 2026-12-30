{ config, pkgs, ... }:

let
  HOME = config.home.homeDirectory;
  state-dir = "${HOME}/server/sftpgo";
  data-dir = "${HOME}/server/data";

  json = pkgs.formats.json { };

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
{
  home.stateVersion = "25.11";

  imports = [ ];

  home.packages = [ pkgs.sftpgo ];

  home.file."${state-dir}/sftpgo.json".source = json.generate "sftpgo.json" sftpgo-config;

  systemd.user.services.sftpgo = {
    Unit = {
      Description = "SFTPGo File Server";
    };

    Service = {
      Type = "simple";

      WorkingDirectory = state-dir;

      ExecStartPre = "${pkgs.coreutils}/bin/test -w ${data-dir}";

      ExecStart = ''
        ${pkgs.sftpgo}/bin/sftpgo serve \
          --config-dir ${state-dir} \
          --config-file sftpgo.json \
          --log-file-path ""
      '';

      Restart = "on-failure";
      RestartSec = "5s";
      UMask = "0077";
      NoNewPrivileges = true;

      # for home-manager switch module reload detection
      Environment = [
        "SFTPGO_CONFIG_REVISION=${builtins.hashString "sha256" (builtins.toJSON sftpgo-config)}"
      ];
    };

    Install.WantedBy = [ "default.target" ];
  };
}
