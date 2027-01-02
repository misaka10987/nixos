{
  systemd.timers.scheduled-reboot = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-05,20 00:00:00 UTC";
      AccuracySec = "1s";
      Unit = "reboot.target";
    };
  };
}
