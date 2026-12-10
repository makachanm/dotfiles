{ pkgs, voidsddm }:
let
  user = "maka";

  coprs = [
    "toroidalfox/kime"
  ];

  packages = [
    "xdg-desktop-portal-kde"
    "sddm"
    "sddm-wayland-plasma"
    "keyd"
    "tuned-ppd"
    "thermald"
    "plasma-integration"
    "plasma-breeze"
    "kinfocenter"
    "kime"
    "zsh"
    "git"
    "ripgrep"
    "neovim"
    "qalculate-qt"
    "fastfetch"
    "yt-dlp"
    "unrar"
    "unar"
    "xz-lzma-compat"
    "lhasa"
    "arj"
    "unace"
    "gcc"
    "gcc-c++"
    "make"
    "patch"
    "cmake"
    "meson"
    "ninja-build"
    "clang"
    "clang-tools-extra"
    "llvm"
    "flex"
    "bison"
    "bison-devel"
    "libfl-static"
    "glibc-static"
    "libstdc++-static"
    "openssl-devel"
    "libcurl-devel"
    "libXinerama-devel"
    "alsa-lib-devel"
    "libasan"
    "libubsan"
    "valgrind"
    "perf"
    "golang"
    "cargo"
    "rust-analyzer"
    "gopls"
    "nodejs-bash-language-server"
    "uv"
    "nodejs22"
    "nodejs22-npm"
    "wl-clipboard"
    "moby-engine"
    "docker-compose"
    "toolbox"
    "libvirt-daemon-kvm"
    "libvirt-daemon-config-network"
    "thorium-browser"
    "ayugram-desktop"
    "steam-devices"
    "gstreamer1-plugins-bad-freeworld"
    "gstreamer1-plugins-ugly"
    "libavcodec-freeworld"
    "libheif-freeworld"
    "plasma-workspace"
    "plasma-desktop"
    "kwin"
    "dolphin"
    "plasma-systemsettings"
    "plasma-nm"
    "plasma-pa"
    "bluedevil"
    "powerdevil"
    "kscreen"
    "kde-gtk-config"
    "polkit-kde"
    "kdeplasma-addons"
    "nix"
    "nix-daemon"
    "spectacle"
    "konsole"
    "ark"
    "gwenview"
    "okular"
    "skanpage"
    "kde-partitionmanager"
    "plasma-discover"
    "plasma-discover-flatpak"
    "plasma-systemmonitor"
    "kde-connect"
    "kwalletmanager5"
    "kfind"
    "okteta"
    "kcolorchooser"
    "kcharselect"
    "kolourpaint"
  ];

  flatpaks = [
    "app.zen_browser.zen"
    "us.zoom.Zoom"
    "com.slack.Slack"
    "dev.vencord.Vesktop"
    "com.spotify.Client"
    "com.notion.app.desktop.notion"
    "md.obsidian.Obsidian"
    "org.gimp.GIMP"
    "org.kde.kdenlive"
    "com.obsproject.Studio"
    "org.videolan.VLC"
    "org.libreoffice.LibreOffice"
    "com.transmissionbt.Transmission"
    "org.kde.filelight"
    "org.kde.krdc"
    "org.kde.isoimagewriter"
    "org.kde.kleopatra"
    "org.kde.kjournaldbrowser"
    "com.valvesoftware.Steam"
    "org.prismlauncher.PrismLauncher"
    "net.pcsx2.PCSX2"
  ];

  keyd = pkgs.writeText "keyd.conf" ''
    [ids]

    *

    [main]

    leftshift+leftmeta+f23 = sysrq
  '';

  sddm = pkgs.writeText "10-voidsddm.conf" ''
    [Theme]
    Current=voidsddm
  '';

  grubDefault = pkgs.writeText "grub" ''
    GRUB_TIMEOUT_STYLE=hidden
    GRUB_TIMEOUT=5
    GRUB_DISTRIBUTOR="$(sed 's, release .*$,,g' /etc/system-release)"
    GRUB_DEFAULT=saved
    GRUB_DISABLE_SUBMENU=true
    GRUB_TERMINAL_OUTPUT="console"
    GRUB_CMDLINE_LINUX="rhgb quiet"
    GRUB_DISABLE_RECOVERY="true"
    GRUB_ENABLE_BLSCFG=true
  '';

  nixLabels = {
    "/nix/store/[^/]+/etc(/.*)?" = "etc_t";
    "/nix/store/[^/]+/lib(/.*)?" = "lib_t";
    "/nix/store/[^/]+/lib/systemd/system(/.*)?" = "systemd_unit_file_t";
    "/nix/store/[^/]+/man(/.*)?" = "man_t";
    "/nix/store/[^/]+/s?bin(/.*)?" = "bin_t";
    "/nix/store/[^/]+/share(/.*)?" = "usr_t";
    "/nix/var/nix/daemon-socket(/.*)?" = "var_run_t";
    "/nix/var/nix/profiles(/per-user/[^/]+)?/[^/]+" = "usr_t";
  };

  asUser = script: ''
    /usr/sbin/runuser -u ${user} -- /usr/bin/env -i HOME=/home/${user} USER=${user} PATH=/usr/bin:/bin /bin/sh -ec ${pkgs.lib.escapeShellArg script}
  '';

  repos = ''
    if ! rpm -q rpmfusion-free-release rpmfusion-nonfree-release >/dev/null; then
      dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm"
    fi
    for copr in ${toString coprs}; do
      if ! dnf copr list | grep -q "/$copr$"; then
        dnf copr enable -y "$copr"
      fi
    done
  '';

  selinux = ''
    labels=$(semanage fcontext -l -C)
    ${pkgs.lib.concatStrings (pkgs.lib.mapAttrsToList (path: type: ''
      echo "$labels" | grep -qF -- ${pkgs.lib.escapeShellArg path} || semanage fcontext -a -t ${type} ${pkgs.lib.escapeShellArg path}
    '') nixLabels)}
    restorecon -R /nix
    systemctl enable --now nix-daemon.socket
  '';

  plymouth = ''
    if [ "$(plymouth-set-default-theme)" != bgrt-nologo ]; then
      src=/usr/share/plymouth/themes
      dst=$src/bgrt-nologo
      mkdir -p $dst
      for f in $src/spinner/*.png; do
        [ "$(basename $f)" = watermark.png ] || cp -f $f $dst/
      done
      sed -e 's|^ImageDir=.*|ImageDir=/usr/share/plymouth/themes/bgrt-nologo|' -e 's|^Name=BGRT$|Name=BGRT (no logo)|' $src/bgrt/bgrt.plymouth > $dst/bgrt-nologo.plymouth
      plymouth-set-default-theme -R bgrt-nologo
    fi
  '';

  dnfPackages = ''
    missing=""
    for p in ${toString packages}; do
      rpm -q --whatprovides "$p" >/dev/null 2>&1 || missing="$missing $p"
    done
    if [ -n "$missing" ]; then
      dnf install -y --skip-unavailable $missing
    fi
  '';

  tailscale = ''
    if ! rpm -q tailscale >/dev/null; then
      curl -fsSL https://tailscale.com/install.sh | sh
    fi
    tailscale set --ssh
  '';

  udev = ''
    cp --no-preserve=mode ${./udev}/* /etc/udev/rules.d/
    udevadm control --reload
  '';

  keydConfig = ''
    mkdir -p /etc/keyd
    if ! cmp -s ${keyd} /etc/keyd/default.conf; then
      cp --no-preserve=mode ${keyd} /etc/keyd/default.conf
      systemctl restart keyd
    fi
    systemctl enable --now keyd
  '';

  sddmConfig = ''
    mkdir -p /etc/sddm.conf.d
    cp --no-preserve=mode ${sddm} /etc/sddm.conf.d/10-voidsddm.conf
    if ! diff -rq ${voidsddm} /usr/share/sddm/themes/voidsddm >/dev/null 2>&1; then
      rm -rf /usr/share/sddm/themes/voidsddm
      cp -r --no-preserve=mode ${voidsddm} /usr/share/sddm/themes/voidsddm
    fi
  '';

  grub = ''
    if ! cmp -s ${grubDefault} /etc/default/grub; then
      cp --no-preserve=mode ${grubDefault} /etc/default/grub
      grub2-mkconfig -o /boot/grub2/grub.cfg
    fi
  '';

  herdr = asUser ''
    if [ ! -x "$HOME/.local/bin/herdr" ]; then
      curl -fsSL https://herdr.dev/install.sh | sh
    fi
  '';

  neovide = asUser ''
    if [ ! -x "$HOME/.local/bin/neovide" ]; then
      mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications" "$HOME/.local/share/icons/hicolor/scalable/apps"
      curl -fsSL https://github.com/neovide/neovide/releases/latest/download/neovide-linux-x86_64.tar.gz | tar xz -C "$HOME/.local/bin" neovide
      chmod +x "$HOME/.local/bin/neovide"
      curl -fsSL https://raw.githubusercontent.com/neovide/neovide/main/assets/neovide.svg -o "$HOME/.local/share/icons/hicolor/scalable/apps/neovide.svg"
      curl -fsSL https://raw.githubusercontent.com/neovide/neovide/main/assets/neovide.desktop | sed "s|^Exec=neovide|Exec=$HOME/.local/bin/neovide|" > "$HOME/.local/share/applications/neovide.desktop"
      command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
    fi
  '';

  claude = asUser ''
    if [ ! -x "$HOME/.local/bin/claude" ]; then
      curl -fsSL https://claude.ai/install.sh | bash
    fi
  '';

  opencode = asUser ''
    if [ ! -x "$HOME/.opencode/bin/opencode" ]; then
      curl -fsSL https://opencode.ai/install | bash -s -- --no-modify-path
    fi
  '';

  agy = asUser ''
    if [ ! -x "$HOME/.local/bin/agy" ]; then
      curl -fsSL https://antigravity.google/cli/install.sh | bash
    fi
  '';

  typst = asUser ''
    if [ ! -x "$HOME/.cargo/bin/typst" ]; then
      cargo install -q --locked typst-cli
    fi
  '';

  zinit = asUser ''
    if [ ! -d "$HOME/.local/share/zinit/zinit.git" ]; then
      git clone -q https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git"
    fi
  '';

  tinymist = asUser ''
    if [ ! -x "$HOME/.local/bin/tinymist" ]; then
      curl -fsSL https://github.com/Myriad-Dreamin/tinymist/releases/latest/download/tinymist-installer.sh | TINYMIST_NO_MODIFY_PATH=1 sh
    fi
  '';

  nil = asUser ''
    if [ ! -x "$HOME/.cargo/bin/nil" ]; then
      cargo install -q --locked --git https://github.com/oxalica/nil nil
    fi
  '';

  luaLs = asUser ''
    if [ ! -x "$HOME/.local/share/lua-language-server/bin/lua-language-server" ]; then
      mkdir -p "$HOME/.local/share/lua-language-server" "$HOME/.local/bin"
      curl -fsSL https://github.com/LuaLS/lua-language-server/releases/download/3.19.2/lua-language-server-3.19.2-linux-x64.tar.gz | tar xz -C "$HOME/.local/share/lua-language-server"
      ln -sf "$HOME/.local/share/lua-language-server/bin/lua-language-server" "$HOME/.local/bin/lua-language-server"
    fi
  '';

  basedpyright = asUser ''
    if [ ! -x "$HOME/.local/bin/basedpyright-langserver" ]; then
      uv tool install -q basedpyright
    fi
  '';

  typescript = asUser ''
    if [ ! -x "$HOME/.local/bin/tsc" ]; then
      npm install -g -s --prefix "$HOME/.local" typescript
    fi
  '';

  vscodeLs = asUser ''
    if [ ! -x "$HOME/.local/bin/vscode-json-language-server" ]; then
      npm install -g -s --prefix "$HOME/.local" vscode-langservers-extracted
    fi
  '';

  yamlLs = asUser ''
    if [ ! -x "$HOME/.local/bin/yaml-language-server" ]; then
      npm install -g -s --prefix "$HOME/.local" yaml-language-server
    fi
  '';

  wrangler = asUser ''
    if [ ! -x "$HOME/.local/bin/wrangler" ]; then
      npm install -g -s --prefix "$HOME/.local" wrangler
    fi
  '';

  taplo = asUser ''
    if [ ! -x "$HOME/.local/bin/taplo" ]; then
      mkdir -p "$HOME/.local/bin"
      curl -fsSL https://github.com/tamasfe/taplo/releases/latest/download/taplo-linux-x86_64.gz | gunzip > "$HOME/.local/bin/taplo"
      chmod +x "$HOME/.local/bin/taplo"
    fi
  '';

  flatpak = asUser ''
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    flatpak remote-add --user --if-not-exists notion-origin https://app.linux-packages.notion.com/notion.flatpakrepo
    for app in ${toString flatpaks}; do
      if ! flatpak info --user "$app" >/dev/null 2>&1; then
        origin=flathub
        [ "$app" = com.notion.app.desktop.notion ] && origin=notion-origin
        flatpak install --user -y --noninteractive "$origin" "$app"
      fi
    done
    for app in $(flatpak list --user --app --columns=application); do
      case " ${toString flatpaks} " in
        *" $app "*) ;;
        *) flatpak uninstall --user -y --noninteractive "$app" ;;
      esac
    done
    flatpak uninstall --user -y --noninteractive --unused
  '';
in
pkgs.writeShellScript "system-apply" ''
  set -e
  export PATH=/usr/bin:/usr/sbin:/bin:/sbin
  ${selinux}
  ${repos}
  ${dnfPackages}
  ${tailscale}
  ${udev}
  ${keydConfig}
  ${sddmConfig}
  ${grub}
  ${plymouth}
  ${herdr}
  ${neovide}
  ${claude}
  ${opencode}
  ${agy}
  ${typst}
  ${zinit}
  ${tinymist}
  ${nil}
  ${luaLs}
  ${basedpyright}
  ${typescript}
  ${vscodeLs}
  ${yamlLs}
  ${wrangler}
  ${taplo}
  ${flatpak}
''
