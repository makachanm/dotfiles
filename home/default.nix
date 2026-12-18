{ lib, pkgs, ... }:
let
  hiddenApps = [
    "im-chooser"
    "org.kde.kmenuedit"
    "thorium-shell"
    "org.kde.plasma.emojier"
  ];
  textMimes = [
    "text/plain"
    "text/english"
    "text/markdown"
    "text/csv"
    "text/tab-separated-values"
    "text/org"
    "text/richtext"
    "text/enriched"
    "text/css"
    "text/javascript"
    "text/rust"
    "text/tcl"
    "text/troff"
    "text/vnd.typst"
    "text/x-authors"
    "text/x-c"
    "text/x-c++"
    "text/x-c++hdr"
    "text/x-c++src"
    "text/x-changelog"
    "text/x-chdr"
    "text/x-cmake"
    "text/x-copying"
    "text/x-credits"
    "text/x-csharp"
    "text/x-csrc"
    "text/x-dockerfile"
    "text/x-go"
    "text/x-haskell"
    "text/x-java"
    "text/x-log"
    "text/x-lua"
    "text/x-makefile"
    "text/x-meson"
    "text/x-nix"
    "text/x-patch"
    "text/x-python"
    "text/x-python2"
    "text/x-python3"
    "text/x-readme"
    "text/x-shellscript"
    "text/x-tex"
    "text/x-uuencode"
    "application/ecmascript"
    "application/javascript"
    "application/json"
    "application/json5"
    "application/sql"
    "application/toml"
    "application/x-awk"
    "application/x-desktop"
    "application/x-fishscript"
    "application/x-perl"
    "application/x-php"
    "application/x-powershell"
    "application/x-ruby"
    "application/x-shellscript"
    "application/x-subrip"
    "application/x-wine-extension-ini"
    "application/x-yaml"
    "application/x-zerosize"
    "application/yaml"
  ];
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

  home.activation.flatpak = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run /usr/bin/mkdir -p "$HOME/.local/share/flatpak/overrides"
    run /usr/bin/cp -r --no-preserve=mode ${./config/flatpak}/. "$HOME/.local/share/flatpak/overrides/"
  '';

  home.activation.featherpad = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.python3}/bin/python3 - \
      ${./config/featherpad/fp.conf} \
      "$HOME/.config/featherpad/fp.conf" \
      "$HOME/.config/mimeapps.list" \
      ${lib.concatStringsSep " " textMimes} <<'PY'
    import configparser, pathlib, sys

    src_fp, dst_fp, mime_path = map(pathlib.Path, sys.argv[1:4])
    mimes = sys.argv[4:]

    def load_ini(path):
        cp = configparser.ConfigParser(interpolation=None, strict=False)
        cp.optionxform = str
        if path.exists():
            cp.read(path, encoding="utf-8")
        return cp

    def write_ini(cp, path):
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("w", encoding="utf-8") as f:
            cp.write(f, space_around_delimiters=False)

    src = load_ini(src_fp)
    dst = load_ini(dst_fp)
    for sec in src.sections():
        if not dst.has_section(sec):
            dst.add_section(sec)
        for k, v in src.items(sec):
            dst.set(sec, k, v)
    write_ini(dst, dst_fp)

    mime_cp = load_ini(mime_path)
    if not mime_cp.has_section("Default Applications"):
        mime_cp.add_section("Default Applications")
    for m in mimes:
        mime_cp.set("Default Applications", m, "featherpad.desktop")
    write_ini(mime_cp, mime_path)
    PY
    [ -x /usr/bin/kbuildsycoca6 ] && run /usr/bin/kbuildsycoca6 >/dev/null 2>&1 || true
  '';
}
