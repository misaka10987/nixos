{ lib, pkgs, ... }:

{
  # Keep SDDM available for manual starts.
  systemd.defaultUnit = lib.mkForce "multi-user.target";

  # Forced blanking ignores normal console activity, so explicitly unblank
  # on the first keyboard event, including from hot-plugged keyboards.
  systemd.services.blank-console = {
    wantedBy = [ "multi-user.target" ];
    after = [
      "getty.target"
      "systemd-vconsole-setup.service"
    ];
    conflicts = [ "display-manager.service" ];
    before = [ "display-manager.service" ];
    path = [
      pkgs.util-linux
      pkgs.libinput
      pkgs.coreutils
    ];
    serviceConfig.Type = "simple";
    script = ''
      setterm --term linux --blank force </dev/tty1 >/dev/tty1
      while read -r device event rest; do
        if [[ "$event" == KEYBOARD_KEY ]]; then
          break
        fi
      done < <(stdbuf -oL libinput debug-events)
    '';
    postStop = ''
      setterm --term linux --blank poke </dev/tty1 >/dev/tty1
    '';
  };

  # Keep the server reachable even when the desktop requests sleep.
  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowHybridSleep = false;
    AllowSuspendThenHibernate = false;
  };
}
