{ config, pkgs, ... }:

let
  home = config.home.homeDirectory;
  stateDir = "${home}/server/sftpgo";
  dataDir = "${home}/server/data";
in
{
  home.packages = [ pkgs.sftpgo ];

  systemd.user.services.sftpgo = {
    Unit = {
      Description = "SFTPGo File Server";
      # ConditionPathIsMountPoint = dataDir;
    };

    Service = {
      Type = "simple";

      WorkingDirectory = stateDir;

      ExecStartPre = "${pkgs.coreutils}/bin/test -w ${dataDir}";

      ExecStart = ''
        ${pkgs.sftpgo}/bin/sftpgo serve \
          --config-dir ${stateDir} \
          --log-file-path ""
      '';

      Environment = [
        "SFTPGO_DATA_PROVIDER__DRIVER=sqlite"
        "SFTPGO_DATA_PROVIDER__NAME=${stateDir}/sftpgo.db"
        "SFTPGO_DATA_PROVIDER__USERS_BASE_DIR=${dataDir}"
        "SFTPGO_DATA_PROVIDER__TRACK_QUOTA=1"

        "SFTPGO_SFTPD__BINDINGS__0__PORT=13022"
        "SFTPGO_HTTPD__BINDINGS__0__PORT=8080"
        "SFTPGO_WEBDAVD__BINDINGS__0__PORT=8081"
        "SFTPGO_FTPD__BINDINGS__0__PORT=0"

        "SFTPGO_HTTPD__WEB_ROOT=/dashboard"
        "SFTPGO_WEBDAVD__BINDINGS__0__PREFIX=/webdav"

        "SFTPGO_HTTPD__TEMPLATES_PATH=${pkgs.sftpgo}/share/sftpgo/templates"
        "SFTPGO_HTTPD__STATIC_FILES_PATH=${pkgs.sftpgo}/share/sftpgo/static"
        "SFTPGO_HTTPD__OPENAPI_PATH=${pkgs.sftpgo}/share/sftpgo/openapi"
        "SFTPGO_SMTP__TEMPLATES_PATH=${pkgs.sftpgo}/share/sftpgo/templates"
      ];

      Restart = "on-failure";
      RestartSec = "5s";
      UMask = "0077";
      NoNewPrivileges = true;
    };

    Install.WantedBy = [ "default.target" ];
  };

  systemd.user.tmpfiles.rules = [
    "d ${stateDir} 0700 - - -"
  ];
}
