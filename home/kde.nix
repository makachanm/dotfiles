{ config, lib, pkgs, ... }:
let
  karousel = pkgs.fetchzip {
    url = "https://github.com/peterfajdiga/karousel/releases/download/v0.18/karousel_0_18.tar.gz";
    hash = "sha256-BNINtARJ7IVZB2cUi9j5U2d+RNAdFvcGr6x8c8YR4Hk=";
    stripRoot = false;
  };
  advancedWeatherWidget = pkgs.fetchzip {
    url = "https://github.com/pnedyalkov91/advanced-weather-widget/releases/download/1.9.2/advanced-weather-widget.plasmoid";
    extension = "zip";
    hash = "sha256-yjz68z4L64YmDYmyK53AhHj9ChynTtW1Z+ZhVmplxGM=";
    stripRoot = false;
  };
  fixedSpacer = length: {
    name = "org.kde.plasma.panelspacer";
    config.General = {
      expanding = false;
      inherit length;
    };
  };
  kimeOsd = pkgs.writeShellScript "kime-osd" (builtins.readFile ./config/osd/kime-osd);
  capslockOsd = pkgs.writeShellScript "capslock-osd" (builtins.readFile ./config/osd/capslock-osd);
  dielageLocation = pkgs.writeShellScript "dielage-location" ''exec ${pkgs.python3}/bin/python3 ${./config/die-lage/dielage-location.py} "$@"'';
  osdService = description: exec: {
    Unit = {
      Description = description;
      After = [ "plasma-workspace-wayland.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${exec}";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install.WantedBy = [ "plasma-workspace-wayland.target" ];
  };
  wallpaperSplash = pkgs.runCommand "wallpaper-splash" { } ''
    cp -r ${./config/ksplash/wallpaper-splash} $out
    chmod -R u+w $out
    substituteInPlace $out/contents/splash/Splash.qml \
      --replace-fail "@wallpaper@" ${lib.escapeShellArg config.programs.plasma.workspace.wallpaper}
  '';
in
{
  programs.plasma = {
    enable = true;

    workspace = {
      lookAndFeel = "org.kde.breezedark.desktop";
      colorScheme = "BreezeDark";
      iconTheme = "breeze-dark";
      wallpaper = "${config.home.homeDirectory}/Pictures/wallpaper/kita.png";
    };

    kscreenlocker.appearance = {
      wallpaper = config.programs.plasma.workspace.wallpaper;
      showMediaControls = false;
    };

    fonts = {
      general = { family = "IBM Plex Sans KR"; pointSize = 10; };
      menu = { family = "IBM Plex Sans KR"; pointSize = 10; };
      toolbar = { family = "IBM Plex Sans KR"; pointSize = 10; };
      small = { family = "IBM Plex Sans KR"; pointSize = 8; };
      fixedWidth = { family = "Monoplex KR"; pointSize = 10; };
    };

    powerdevil = {
      AC = {
        inhibitLidActionWhenExternalMonitorConnected = true;
        powerButtonAction = "hibernate";
        autoSuspend.idleTimeout = 1800;
      };
      battery = {
        inhibitLidActionWhenExternalMonitorConnected = true;
        powerButtonAction = "hibernate";
      };
      lowBattery = {
        inhibitLidActionWhenExternalMonitorConnected = true;
        powerButtonAction = "hibernate";
        autoSuspend.action = "hibernate";
      };
    };

    input.touchpads = [
      {
        name = "ELAN06C7:00 04F3:3193 Touchpad";
        vendorId = "04f3";
        productId = "3193";
        naturalScroll = true;
      }
    ];

    kwin.virtualDesktops = {
      number = 4;
      rows = 2;
    };

    desktop.widgets = [ ];

    panels = [
      {
        location = "top";
        height = 39;
        floating = false;
        opacity = "opaque";
        extraSettings = "if (isPlasma6) { panel.floatingApplets = true; }";
        widgets = [
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.pager"
          (fixedSpacer 5)
          "com.drissner.dielage"
          {
            name = "org.kde.plasma.advanced-weather-widget";
            config.General = {
              autoDetectLocation = true;
              weatherProvider = "bbc";
              alertNotificationsEnabled = false;
              notificationSpaceWeatherEnabled = false;
              panelInfoMode = "simple";
              panelSimpleHorizontalContent = "icon_only";
              panelSimpleTempShadowEnabled = false;
              simpleIconSizeMode = "auto";
              simpleIconSizeManual = 24;
              panelUseSystemFont = false;
              panelFontFamily = "IBM Plex Sans";
              panelFontSize = 9;
              panelFontBold = false;
              tooltipItemOrder = "temperature;condition;humidity;preciprate";
              tooltipIconSize = 24;
              tooltipIconTheme = "symbolic";
              tooltipSymbolicVariant = "light";
              widgetLayoutMode = "simple";
              widgetMinWidthMode = "manual";
              widgetMinWidth = 600;
              widgetMinHeightMode = "manual";
              widgetMinHeight = 400;
              widgetSimpleDetailsOrder = "humidity;preciprate";
              simpleShowSunriseSunset = false;
              simpleShowForecastCompass = false;
              forecastDays = 5;
              radarEnabled = false;
              useSystemFont = false;
              fontFamily = "IBM Plex Sans";
              fontSize = 16;
            };
          }
          (fixedSpacer 3)
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.panelspacer"
          {
            name = "org.kde.plasma.icontasks";
            config.General.launchers = [
              "preferred://browser"
              "applications:thorium-browser.desktop"
              "preferred://filemanager"
              "applications:nvim-qt.desktop"
              "applications:com.slack.Slack.desktop"
              "applications:md.obsidian.Obsidian.desktop"
              "applications:dev.vencord.Vesktop.desktop"
              "applications:com.ayugram.desktop.desktop"
              "applications:com.spotify.Client.desktop"
              "applications:com.valvesoftware.Steam.desktop"
              "applications:org.prismlauncher.PrismLauncher.desktop"
            ];
          }
          "org.kde.plasma.panelspacer"
          {
            name = "org.kde.plasma.kvitals";
            config.General = {
              pinnedMetrics = "cpu/usage,cpu/freq,ram/used";
              showSeparators = false;
            };
            extraConfig = "(widget) => { widget.globalShortcut = 'Meta+Shift+V'; }";
          }
          (fixedSpacer 4)
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.notifications"
          (fixedSpacer 4)
          "org.kde.plasma.battery"
          {
            name = "org.kde.plasma.digitalclock";
            config.Appearance = {
              dateFormat = "custom";
              customDateFormat = "yyyy MMM dd";
              displayTimezoneFormat = "UTCOffset";
              fontFamily = "IBM Plex Sans";
              fontSize = 7;
              fontStyleName = "Text";
              fontWeight = 450;
              showDate = false;
              use24hFormat = 0;
            };
          }
          "org.kde.plasma.marginsseparator"
        ];
      }
      {
        location = "bottom";
        alignment = "right";
        lengthMode = "fit";
        hiding = "autohide";
        floating = true;
        height = 40;
        widgets = [
          "org.kde.plasma.timer"
          {
            name = "org.forgedRice.plasma.mediacontroller.improved";
            config.General = {
              accentColorSource = "art";
              compactAlbumArt = "auto";
              compactAlbumArtShape = "fit";
              compactAlbumArtSize = 25;
              compactProgressColorSource = "art";
              compactProgressHeight = 4;
              compactProgressPosition = "bottom";
              enableScrollingText = false;
              expandedBackgroundSource = "theme";
              hideWhenIdle = true;
              ignoredPlayers = "zen,org.kde.haruna";
              visualizerBars = 40;
              visualizerBehindOpacity = 0.2;
              visualizerColorSource = "art";
              visualizerPositionCompact = "behind";
              visualizerUseRealAudio = true;
            };
          }
          "org.kde.plasma.marginsseparator"
          {
            name = "org.kde.plasma.systemtray";
            config.General = {
              extraItems = [
                "org.kde.plasma.networkmanagement"
                "org.kde.plasma.bluetooth"
                "org.kde.plasma.volume"
                "org.kde.plasma.brightness"
                "org.kde.plasma.clipboard"
              ];
              shownItems = [
                "org.kde.plasma.networkmanagement"
                "org.kde.plasma.bluetooth"
                "org.kde.plasma.volume"
                "org.kde.plasma.brightness"
                "org.kde.plasma.clipboard"
              ];
              disabledStatusNotifiers = "Xwayland Video Bridge,kime";
            };
          }
          {
            name = "org.kde.plasma.kickerdash";
            config.General = {
              highlightNewlyInstalledApps = false;
              showRecentApps = false;
              showRecentDocs = false;
            };
            extraConfig = "(widget) => { widget.globalShortcut = 'Meta+Shift+Space'; }";
          }
          "org.kde.plasma.marginsseparator"
        ];
      }
    ];

    shortcuts = {
      kwin = {
        "karousel-focus-left" = "Meta+Q";
        "karousel-focus-right" = "Meta+W";
        "karousel-focus-up" = [ ];
        "karousel-focus-down" = [ ];
        "karousel-column-move-left" = "Meta+A";
        "karousel-column-move-right" = "Meta+S";
        "karousel-column-width-increase" = "Meta+E";
        "karousel-column-width-decrease" = "Meta+D";
        "karousel-column-width-maximize" = "Meta+Z";
        "Window Fullscreen" = [ ];
        "Window Close" = [ "Meta+Backspace" "Alt+F4" ];
        "Window Restore" = [ ];
        "karousel-window-toggle-floating" = "Meta+Shift+Z";
        "karousel-column-toggle-stacked" = [ ];
        "karousel-cycle-preset-widths" = [ ];
        "karousel-column-move-to-next-desktop" = [ ];
        "Switch to Next Desktop" = "Meta+Tab";
        "Walk Through Windows" = "Alt+Tab";
        "Walk Through Windows (Reverse)" = "Alt+Shift+Tab";
        "Window to Next Screen" = "Meta+Shift+Tab";
        "Overview" = [ ];
        "Show Desktop" = [ ];
        "disableInputCapture" = [ ];
      };
      plasmashell = {
        "manage activities" = [ ];
        "next activity" = [ ];
        "previous activity" = [ ];
        "show-on-mouse-pos" = "Meta+V";
        "activate application launcher" = [ ];
      };
      ksmserver = {
        "Lock Session" = [ "Meta+L" "Screensaver" ];
        "Log Out" = [ "Meta+Shift+Esc" "Ctrl+Alt+Del" ];
      };
      "services/org.kde.krunner.desktop"._launch = "Meta+Space";
      "services/org.kde.dolphin.desktop"._launch = [ ];
      "services/org.kde.spectacle.desktop" = {
        RectangularRegionScreenShot = "Meta+X";
        FullScreenScreenShot = "Meta+Shift+X";
      };
    };

    hotkeys.commands = {
      settings = {
        name = "System Settings";
        key = "Meta+,";
        command = "systemsettings";
      };
      terminal = {
        name = "Terminal";
        key = "Meta+C";
        command = "konsole";
      };
      systemMonitor = {
        name = "System Monitor";
        key = "Ctrl+Shift+Esc";
        command = "plasma-systemmonitor";
      };
    };

    configFile = {
      kdeglobals.General = {
        TerminalApplication = "konsole";
        TerminalService = "org.kde.konsole.desktop";
      };
      kwinrc.Plugins = {
        karouselEnabled = true;
        desktopchangeosdEnabled = true;
        diminactiveEnabled = true;
        glideEnabled = true;
        scaleEnabled = false;
        zoomEnabled = false;
      };
      kwinrc.Script-karousel = {
        untileOnDrag = false;
        gapsOuterTop = 10;
        gapsOuterBottom = 10;
        gapsOuterLeft = 10;
        gapsOuterRight = 10;
        gapsInnerHorizontal = 10;
        gapsInnerVertical = 10;
        gestureScroll = true;
        presetWidths = "10%, 20%, 30%, 40%, 50%, 60%, 70%, 80%, 90%, 100%";
      };
      kwinrc.ModifierOnlyShortcuts.Meta = "";
      kwinrc.Wayland.InputMethod = "/usr/share/applications/kime.desktop";
      kwinrc.Windows = {
        RollOverDesktops = true;
        FocusStealingPreventionLevel = 2;
        ElectricBorderMaximize = false;
        ElectricBorderTiling = false;
      };
      kdeglobals.KScreen.XwaylandClientsScale = false;
      kdeglobals."KFileDialog Settings" = {
        "Allow Expansion" = false;
        "Automatically select filename extension" = true;
        "Breadcrumb Navigation" = false;
        "Decoration position" = 2;
        "Preview Width" = 328;
        "Show Full Path" = false;
        "Show Inline Previews" = true;
        "Show Preview" = false;
        "Show Speedbar" = true;
        "Show hidden files" = false;
        "Sort by" = "Date";
        "Sort directories first" = true;
        "Sort hidden files last" = false;
        "Sort reversed" = false;
        "Speedbar Width" = 154;
        "View Style" = "DetailTree";
      };
      kwinrc.Effect-overview.BorderActivate = 9;
      kwinrc.Effect-zoom = {
        InitialZoom = 2.303391780121849;
        ZoomFactor = 1.05;
      };
      ksplashrc.KSplash = {
        Engine = "KSplashQML";
        Theme = "wallpaper-splash";
      };
      dolphinrc = {
        DetailsMode.PreviewSize = 32;
        "KFileDialog Settings" = {
          "Places Icons Auto-resize" = false;
          "Places Icons Static Size" = 22;
        };
        MainWindow.MenuBar = "Disabled";
      };
      okularrc = {
        General = {
          LockSidebar = true;
          ShowSidebar = false;
        };
        MainWindow.MenuBar = "Disabled";
      };
      spectaclerc.Annotations = {
        annotationToolType = 3;
        freehandShadow = false;
        freehandStrokeColor = "255,255,255";
        freehandStrokeWidth = 15;
        highlighterStrokeColor = "255,255,255";
        rectangleFillColor = "255,255,255";
        rectangleShadow = false;
        rectangleStrokeColor = "0,0,0,0";
      };
      "plasma-localerc".Formats = {
        LANG = "en_US.UTF-8";
        LC_MEASUREMENT = "ko_KR.UTF-8";
        LC_MONETARY = "ko_KR.UTF-8";
        LC_NUMERIC = "ko_KR.UTF-8";
      };
      gwenviewrc.MainWindow.MenuBar = "Disabled";
      kuriikwsfilterrc.General = {
        EnableWebShortcuts = true;
        KeywordDelimiter = ":";
        UsePreferredWebShortcutsOnly = false;
      };
      plasmanotifyrc.Notifications.PopupPosition = "BottomRight";
    };
  };

  programs.konsole = {
    enable = true;
    defaultProfile = "Mono";
    customColorSchemes.Mono = ./config/konsole/Mono.colorscheme;
    profiles.Mono = {
      colorScheme = "Mono";
      font = {
        name = "Monoplex KR";
        size = 13;
      };
      extraConfig = {
        "Cursor Options".CursorShape = 0;
        General = {
          ShowTerminalSizeHint = false;
          TerminalCenter = true;
          TerminalMargin = 10;
        };
        Scrolling.ScrollBarPosition = 2;
        "Terminal Features".BlinkingCursorEnabled = true;
      };
    };
    extraConfig = {
      KonsoleWindow.ShowMenuBarByDefault = false;
      TabBar = {
        TabBarVisibility = "AlwaysHideTabBar";
        NewTabButton = false;
        CloseTabButton = "None";
      };
      "MainWindow/Toolbar mainToolBar".Hidden = true;
      "MainWindow/Toolbar sessionToolbar".Hidden = true;
    };
  };

  home.packages = [
    (pkgs.writeShellScriptBin "qdbus" ''exec /usr/lib64/qt6/bin/qdbus "$@"'')
  ];

  home.file.".local/share/kwin/scripts/karousel".source = "${karousel}/karousel";
  xdg.dataFile = {
    "plasma/plasmoids/org.kde.plasma.advanced-weather-widget".source = advancedWeatherWidget;
    "plasma/look-and-feel/wallpaper-splash".source = wallpaperSplash;
  };

  systemd.user.services = {
    kime-osd = osdService "kime input method OSD indicator for KDE Plasma" kimeOsd;
    capslock-osd = osdService "Caps Lock OSD indicator for KDE Plasma" capslockOsd;
    dielage-location = {
      Unit = {
        Description = "Update Die Lage current weather location via IP geolocation";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${dielageLocation}";
      };
      Install.WantedBy = [ "plasma-workspace-wayland.target" ];
    };
  };

  systemd.user.timers.dielage-location = {
    Unit.Description = "Periodically update Die Lage current weather location";
    Timer = {
      OnBootSec = "30s";
      OnUnitActiveSec = "10m";
      Unit = "dielage-location.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };

  home.activation.dielage = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -f "$HOME/.config/die-lage/config.json" ]; then
      run ${pkgs.python3}/bin/python3 - ${./config/die-lage/config.json} "$HOME/.config/die-lage/config.json" <<'PY'
    import json, os, pathlib, sys
    src = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
    dst_path = pathlib.Path(sys.argv[2])
    try:
        dst = json.loads(dst_path.read_text(encoding="utf-8"))
        auto = [x for x in dst.get("weather_locations", []) if str(x.get("name", "")).startswith("현재 위치")]
        if auto:
            src["weather_locations"] = auto[:1] + [x for x in src.get("weather_locations", []) if not str(x.get("name", "")).startswith("현재 위치")]
    except Exception:
        pass
    tmp = dst_path.with_name(f"{dst_path.name}.tmp.{os.getpid()}")
    tmp.write_text(json.dumps(src, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    tmp.chmod(0o600)
    tmp.replace(dst_path)
    PY
    else
      run /usr/bin/install -Dm600 ${./config/die-lage/config.json} "$HOME/.config/die-lage/config.json"
    fi
  '';
}
