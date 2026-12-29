{
  config,
  lib,
  pkgs,
  ...
}:
{
  system.stateVersion = "25.11";

  imports = [ ];

  programs.git = {
    enable = true;
    lfs.enable = true;
  };

  programs.firejail.enable = true;

  programs.gnupg.agent = {
    enable = true;
  };

  environment.systemPackages = with pkgs; [
    # editor
    # use `pkgs.symlinkJoin` so that `helix` can be called as `helix` instead of `hx`
    (pkgs.symlinkJoin {
      name = "helix";
      paths = [ pkgs.helix ];
      postBuild = ''
        ln -s ${pkgs.helix}/bin/hx $out/bin/helix
      '';
    })

    home-manager

    nixfmt

    nushell
    carapace
    starship

    gitui
    llvmPackages_22.clangUseLLVM
    cargo
    bun
    uv

    wget
    openssl
    bottom
    bat
    systemctl-tui

    fastfetch
  ];
}
