{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (import ./users.nix) users groups;
  usernames = builtins.attrNames users;
  members =
    group: builtins.filter (name: builtins.elem group (users.${name}.groups or [ ])) usernames;
  data = "${config.home.homeDirectory}/server/data";
  state = "${config.home.homeDirectory}/server/samba";
  podman = "${pkgs.podman}/bin/podman";

  # Empty "valid users" would allow everyone.
  shares = lib.filterAttrs (_: names: names != [ ]) (
    lib.mapAttrs (name: _: [ name ]) users
    // lib.mapAttrs (group: _: members group) groups
    // {
      public = usernames;
    }
  );

  # Container UID 0 maps to nas on the host, including for mode 0600 files.
  smbConf = pkgs.writeText "smb.conf" (
    ''
      [global]
        server role = standalone server
        netbios name = PISCES-NAS
        server min protocol = SMB3_00
        server smb encrypt = required
        smb ports = 445
        disable netbios = yes
        map to guest = Never
        invalid users = root nobody
        load printers = no
        printing = bsd
        printcap name = /dev/null
        hosts allow = 127.0.0.1 ::/0 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16
        hosts deny = ALL
        state directory = /var/lib/samba
        private dir = /var/lib/samba/private
        passdb backend = tdbsam
        log level = 1 auth_json_audit:2
        log file = /dev/stderr
        max log size = 0
    ''
    + lib.concatStringsSep "\n" (
      lib.mapAttrsToList (name: allowed: ''
        [${name}]
          path = /data/${name}
          valid users = ${lib.concatStringsSep " " allowed}
          access based share enum = yes
          read only = no
          follow symlinks = no
          force user = root
          create mask = 0600
          directory mask = 0700
      '') shares
    )
  );

  passwd = pkgs.writeText "passwd" (
    ''
      root:x:0:0:root:/root:/bin/false
      nobody:x:65534:65534:nobody:/:/bin/false
    ''
    + lib.concatStrings (
      lib.imap0 (i: name: "${name}:x:${toString (1000 + i)}:100:SMB:/:/bin/false\n") usernames
    )
  );

  image = pkgs.dockerTools.buildLayeredImage {
    name = "nas-samba";
    contents = [
      pkgs.samba
      pkgs.coreutils
    ];
    extraCommands = ''
      mkdir -p etc/samba var/{lock/samba,lib/samba,cache/samba,log/samba} run/samba data tmp root
      ln -s /run var/run
      cp ${smbConf} etc/samba/smb.conf
      cp ${passwd} etc/passwd
      printf 'root:x:0:\nusers:x:100:\nnobody:x:65534:\n' > etc/group
      printf 'passwd: files\ngroup: files\nhosts: files dns\n' > etc/nsswitch.conf
    '';
    config.Cmd = [
      "${pkgs.samba}/sbin/smbd"
      "--foreground"
      "--no-process-group"
      "--debug-stdout"
    ];
  };
  tag = "localhost/nas-samba:${image.imageTag}";
  prepare = pkgs.writeShellScript "prepare-samba" ''
    set -eu
    test -w ${lib.escapeShellArg data}
    ${pkgs.coreutils}/bin/mkdir -p ${
      lib.escapeShellArgs (
        [ "${state}/private" ] ++ map (name: "${data}/${name}") (builtins.attrNames shares)
      )
    }
    ${podman} image exists ${tag} || ${podman} load -i ${image}
  '';
in
assert
  lib.intersectLists [ "global" "homes" "printers" ] (usernames ++ builtins.attrNames groups) == [ ];
assert lib.intersectLists [ "root" "nobody" ] usernames == [ ];
assert lib.all (name: builtins.stringLength name <= 31) usernames;
{
  systemd.user.services.samba = {
    Unit.Description = "NAS Samba (rootless Podman)";
    Service = {
      UMask = "0077";
      # The suffix supplies Fail2ban's IPv6 prefix length.
      SyslogIdentifier = "nas-samba-audit-64";
      ExecStartPre = "${prepare}";
      ExecStart = lib.escapeShellArgs [
        podman
        "run"
        "--rm"
        "--replace"
        "--name=nas-samba"
        "--hostname=pisces-nas"
        "--pull=never"
        "--network=pasta"
        "--publish=10445:445/tcp"
        "--volume=${data}:/data"
        "--volume=${state}:/var/lib/samba"
        tag
      ];
      ExecStop = "${podman} stop --ignore nas-samba";
      Restart = "on-failure";
      RestartSec = 5;
      TimeoutStartSec = 300;
    };
    Install.WantedBy = [ "default.target" ];
  };
}
