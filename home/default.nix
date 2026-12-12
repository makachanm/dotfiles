{ lib, pkgs, ... }:
let
  hiddenApps = [
    "im-chooser"
    "org.kde.kmenuedit"
    "thorium-shell"
    "org.kde.plasma.emojier"
  ];
  kimeOsd = pkgs.writeShellScript "kime-osd" (builtins.readFile ./config/kime/kime-osd);
  monoplexKr = pkgs.fetchzip {
    url = "https://github.com/y-kim/monoplex/releases/download/monoplex-kr-1.3.0/MonoplexKR_v1.3.0.zip";
    hash = "sha256-xS7roeLI3f1AcVM0SxxEOATVNBBCQcKhxWhltqpUyU4=";
  };
  imeFlags = "--ozone-platform=wayland --enable-wayland-ime --wayland-text-input-version=3";
  thoriumFlags = imeFlags + " --password-store=basic";
  autostart = name: exec: {
    text = ''
      [Desktop Entry]
      Type=Application
      Name=${name}
      Exec=${exec}
      NoDisplay=true
      X-KDE-autostart-phase=2
    '';
  };
in
{
  imports = [
    ./kde.nix
  ];

  home.username = "maka";
  home.homeDirectory = "/home/maka";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
  programs.man.enable = false;

  xdg.mime.enable = false;

  xdg.userDirs = {
    enable = true;
    package = null;
    projects = null;
  };

  systemd.user.sessionVariables = {
    GTK_IM_MODULE = "kime";
    QT_IM_MODULE = "kime";
    QT_IM_MODULES = "wayland;kime";
    XMODIFIERS = "@im=kime";
    SDL_IM_MODULE = "kime";
    GLFW_IM_MODULE = "kime";
    INPUT_METHOD = "kime";
  };

  fonts.fontconfig = {
    enable = true;
    antialiasing = true;
    hinting = "slight";
    subpixelRendering = "rgb";
    defaultFonts.monospace = [
      "Monoplex KR"
      "Noto Sans Mono CJK KR"
      "Noto Sans Mono"
    ];
  };

  xdg.configFile = {
    "autostart/org.fkoehler.KTailctl.desktop" = autostart "KTailctl" "flatpak run --command=ktailctl org.fkoehler.KTailctl";
    "autostart/kime-osd.desktop" = autostart "kime OSD" "${kimeOsd}";
    "kime/config.yaml".source = ./config/kime/config.yaml;
    "tmux/tmux.conf".source = ./config/tmux/tmux.conf;
    "tmux/plugins/tmux-resurrect".source = "${pkgs.tmuxPlugins.resurrect}/share/tmux-plugins/resurrect";
    "tmux/plugins/tmux-continuum".source = "${pkgs.tmuxPlugins.continuum}/share/tmux-plugins/continuum";
    "nvim".source = ./config/nvim;
    "lazygit/config.yml".source = ./config/lazygit/config.yml;
    "thorium/thorium-flags.conf".text = thoriumFlags;
  };

  xdg.dataFile = {
    "applications/com.slack.Slack.desktop".text = ''
      [Desktop Entry]
      Name=Slack
      Exec=flatpak run --command=com.slack.Slack com.slack.Slack ${imeFlags} %U
      Icon=com.slack.Slack
      Type=Application
      StartupNotify=true
      StartupWMClass=Slack
      Categories=Network;InstantMessaging;
      MimeType=x-scheme-handler/slack;
    '';
    "applications/dev.vencord.Vesktop.desktop".text = ''
      [Desktop Entry]
      Name=Vesktop
      Exec=flatpak run --command=startvesktop dev.vencord.Vesktop ${imeFlags} %U
      Icon=dev.vencord.Vesktop
      Type=Application
      StartupWMClass=vesktop
      Categories=Network;
      MimeType=x-scheme-handler/discord;
    '';
    "fonts/NordwandMono".source = ./assets/fonts/NordwandMono;
    "fonts/MonoplexKR".source = monoplexKr;
  };

  home.file = {
    ".zshrc".source = ./config/zsh/zshrc;
    "Pictures/wallpaper/PIA26702~orig.png".source = ./assets/wallpaper + "/PIA26702~orig.png";
    "Pictures/wallpaper/untitled_01154_upscaled_4k.png".source = ./assets/wallpaper + "/untitled_01154_upscaled_4k.png";
    "Pictures/wallpaper/kita.png".source = ./assets/wallpaper + "/kita.png";
  };

  home.packages = [
    pkgs.lazygit
    (pkgs.writeShellScriptBin "vim" ''exec /usr/bin/nvim "$@"'')
    (pkgs.writeShellScriptBin "vi" ''exec /usr/bin/nvim "$@"'')
    (pkgs.writeShellScriptBin "vimdiff" ''exec /usr/bin/nvim -d "$@"'')
  ];

  home.activation.hideApps = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    for app in ${lib.concatStringsSep " " hiddenApps}; do
      for dir in "$HOME/.local/share/flatpak/exports/share" /var/lib/flatpak/exports/share /usr/share; do
        src="$dir/applications/$app.desktop"
        if [ -f "$src" ]; then
          dest="$HOME/.local/share/applications/$app.desktop"
          run /usr/bin/install -Dm644 "$src" "$dest"
          run /usr/bin/sed -i -e '/^NoDisplay=/d' -e '0,/^\[Desktop Entry\]$/s//[Desktop Entry]\nNoDisplay=true/' "$dest"
          break
        fi
      done
    done
  '';

  home.activation.flatpak =lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run /usr/bin/mkdir -p "$HOME/.local/share/flatpak/overrides"
    run /usr/bin/cp -r --no-preserve=mode ${./config/flatpak}/. "$HOME/.local/share/flatpak/overrides/"
  '';
}
