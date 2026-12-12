{ config, lib, pkgs, ... }:
let
  karousel = pkgs.fetchzip {
    url = "https://github.com/peterfajdiga/karousel/releases/download/v0.18/karousel_0_18.tar.gz";
    hash = "sha256-BNINtARJ7IVZB2cUi9j5U2d+RNAdFvcGr6x8c8YR4Hk=";
    stripRoot = false;
  };
  advancedWeatherWidgetSrc = pkgs.fetchzip {
    url = "https://github.com/pnedyalkov91/advanced-weather-widget/releases/download/1.9.2/advanced-weather-widget.plasmoid";
    extension = "zip";
    hash = "sha256-yjz68z4L64YmDYmyK53AhHj9ChynTtW1Z+ZhVmplxGM=";
    stripRoot = false;
  };
  advancedWeatherWidget = pkgs.runCommand "advanced-weather-widget" { nativeBuildInputs = [ pkgs.python3 ]; } ''
    cp -r --no-preserve=mode ${advancedWeatherWidgetSrc} $out
    python3 - <<'PY' "$out"
    import pathlib, sys
    root = pathlib.Path(sys.argv[1])

    def patch(rel, replacements):
        p = root / rel
        text = p.read_text()
        for old, new in replacements:
            assert old in text, f"Missing target in {rel}: {old!r}"
            text = text.replace(old, new, 1)
        p.write_text(text)

    patch("contents/ui/TooltipContent.qml", [
        ("readonly property int ttMaxWidth: ttWidthAuto ? 480 : Math.max(200, ttWidthManual)",
         "readonly property int ttMaxWidth: ttWidthAuto ? 560 : Math.max(200, ttWidthManual)"),
        ("var effectiveCols = Math.min(3, _ttItemCount);\n        // Each column: icon + 5px spacing + ~100px text + 10px col spacing\n        var colW = ttIconSize + 5 + 100 + 10;",
         "var effectiveCols = Math.min(2, _ttItemCount);\n        var colW = ttIconSize + 5 + 150 + 10;"),
        ("return Kirigami.Theme.defaultFont;",
         "return Qt.font({ family: \"IBM Plex Sans\", pixelSize: Math.max(16, Math.round(Kirigami.Theme.defaultFont.pixelSize * 1.35)) });"),
        ("font.pixelSize: Kirigami.Theme.smallFont.pixelSize",
         "font.pixelSize: Math.max(13, ttRoot.ttFont.pixelSize - 2)\n            font.family: ttRoot.ttFont.family"),
        ("columns: 3",
         "columns: Math.min(2, Math.max(1, ttIconRepeater.count))"),
        ("var pTxt = r.precipValue(r.precipMmh);",
         "var pTxt = W.isNotSupported(r.precipMmh) && r.dailyData && r.dailyData.length > 0 && !isNaN(r.dailyData[0].precipProb) ? Math.round(r.dailyData[0].precipProb) + \"%\" : r.precipValue(r.precipMmh);"),
    ])

    patch("contents/ui/SimpleView.qml", [
        ("case \"preciprate\":   return weatherRoot.precipValue(weatherRoot.precipMmh);",
         "case \"preciprate\":   return W.isNotSupported(weatherRoot.precipMmh) && weatherRoot.dailyData && weatherRoot.dailyData.length > 0 && !isNaN(weatherRoot.dailyData[0].precipProb) ? Math.round(weatherRoot.dailyData[0].precipProb) + \"%\" : weatherRoot.precipValue(weatherRoot.precipMmh);"),
    ])
    PY
  '';
  fixedSpacer = length: {
    name = "org.kde.plasma.panelspacer";
    config.General = {
      expanding = false;
      inherit length;
    };
  };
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
          (fixedSpacer 5)
          "org.kde.plasma.pager"
          (fixedSpacer 5)
          {
            name = "org.forgedRice.plasma.mediacontroller.improved";
            config.General = {
              accentColorSource = "art";
              compactAlbumArt = "hide";
              compactAlbumArtShape = "fit";
              compactAlbumArtSize = 25;
              compactMaxWidth = 5;
              compactProgressColorSource = "art";
              compactProgressHeight = 4;
              compactProgressPosition = "bottom";
              compactShowProgress = true;
              enableScrollingText = false;
              expandedBackgroundSource = "theme";
              hideWhenIdle = true;
              visualizerBars = 40;
              visualizerBehindOpacity = 0.2;
              visualizerColorSource = "art";
              visualizerPositionCompact = "behind";
              visualizerUseRealAudio = true;
            };
          }
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.panelspacer"
          "org.kde.plasma.marginsseparator"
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
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.panelspacer"
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.keyboardindicator"
          (fixedSpacer 3)
          {
            name = "org.kde.plasma.kvitals";
            config.General = {
              activeProfileId = "ed9157dc-f2b3-4bf8-998f-4fdc8bbfb653";
              backgroundType = "translucent";
              fontFamily = "IBM Plex Sans Medm";
              iconSize = 18;
              labelOpacity = 1;
              mergeFamilyMetrics = false;
              migrationDone = true;
              pinnedMetrics = "cpu/usage,ram/percentage,bat/power";
              profileList = ''{"version":1,"profiles":[{"id":"ed9157dc-f2b3-4bf8-998f-4fdc8bbfb653","name":"Default","createdAt":1794804264811,"isDefault":true,"data":{"pinnedMetrics":"cpu/usage,ram/percentage,bat/power","cpuEnabled":true,"cpuSubMetrics":"usage,freq,temp","cpuVisibility":"both","ramEnabled":true,"ramSubMetrics":"percentage","ramWidgetShowBoth":false,"ramVisibility":"both","ramUnit":"GiB","swapEnabled":false,"swapSubMetrics":"percent,used","swapVisibility":"both","tempEnabled":true,"tempLabel":"System","tempVisibility":"both","tempSensor":"auto","tempSelection":"","tempLabels":"","gpuEnabled":true,"gpuSubMetrics":"usage,vram,temp","gpuVisibility":"both","batEnabled":true,"batSubMetrics":"percentage,power","batVisibility":"both","netEnabled":true,"netSubMetrics":"down,up","netVisibility":"both","diskEnabled":false,"diskSubMetrics":"read,write","diskVisibility":"both","fanEnabled":false,"fanVisibility":"both","uptimeEnabled":false,"uptimeVisibility":"both","cpuLabel":"CPU","ramLabel":"RAM","swapLabel":"SWAP","diskLabel":"DSK","diskLabels":"","netLabel":"NET","networkInterface":"auto","showNetworkIp":false,"batteryDevice":"auto","batLabel":"BAT","gpuSelection":"","gpuLabels":"","fanLabel":"FAN","fanLabels":"","coolantLabels":"","displayMode":"icons","layoutType":"horizontal","iconSize":18,"mergeFamilyMetrics":false,"showSeparators":false,"backgroundType":"translucent","panelPadding":0,"cpuIcon":"cpu-symbolic","ramIcon":"memory-symbolic","swapIcon":"memory-symbolic","tempIcon":"temperature-symbolic","gpuIcon":"gpu-symbolic","batteryIcon":"battery-symbolic","powerIcon":"voltage-symbolic","networkIcon":"network-symbolic","diskIcon":"storage-symbolic","fanIcon":"fan-symbolic","uptimeIcon":"system-symbolic","fontFamily":"IBM Plex Sans Medm","fontSize":0,"fontBold":false,"metricOrder":"cpu,ram,swap,temp,gpu,bat,net,disk,fan,uptime","updateInterval":2000,"useCustomColors":false,"iconColor":"","labelColor":"","fontColor":"","enableThresholdColors":false,"warningColor":"#e5a50a","criticalColor":"#da4453","cpuWarningThreshold":70,"cpuCriticalThreshold":90,"tempWarningThreshold":60,"tempCriticalThreshold":85,"systemWarningThreshold":60,"systemCriticalThreshold":85,"ramWarningThreshold":70,"ramCriticalThreshold":90,"swapWarningThreshold":70,"swapCriticalThreshold":90,"ramTempWarningThreshold":60,"ramTempCriticalThreshold":85,"gpuWarningThreshold":70,"gpuCriticalThreshold":90,"gpuTempWarningThreshold":60,"gpuTempCriticalThreshold":85,"batteryWarningThreshold":30,"batteryCriticalThreshold":15,"diskWarningThreshold":80,"diskCriticalThreshold":90,"diskTempWarningThreshold":45,"diskTempCriticalThreshold":60,"coolantTempWarningThreshold":40,"coolantTempCriticalThreshold":50,"tempUnit":"C","networkUnit":"bytes","fanUnit":"rpm","fanMaxRpm":2000,"labelOpacity":1,"separatorOpacity":0.4}}]}'';
              shortcutInitialized = true;
              showSeparators = false;
            };
            extraConfig = "(widget) => { widget.globalShortcut = 'Meta+Shift+V'; }";
          }
          {
            name = "org.kde.plasma.advanced-weather-widget";
            config.General = {
              autoDetectLocation = true;
              weatherProvider = "bbc";
              alertNotificationsEnabled = false;
              notificationSpaceWeatherEnabled = false;
              panelInfoMode = "simple";
              panelSimpleLayoutType = 0;
              panelSimpleHorizontalContent = "icon_only";
              panelSimpleIconStyle = "symbolic";
              simpleIconSizeMode = "auto";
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
              widgetIconTheme = "symbolic";
              radarEnabled = false;
              useSystemFont = false;
              fontFamily = "IBM Plex Sans";
              fontSize = 16;
            };
          }
          {
            name = "org.kde.plasma.battery";
            config.General.showPercentage = true;
          }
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
          "org.kde.plasma.marginsseparator"
          "org.kde.plasma.marginsseparator"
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
                "org.kde.plasma.notifications"
              ];
              shownItems = [
                "org.kde.plasma.networkmanagement"
                "org.kde.plasma.bluetooth"
                "org.kde.plasma.volume"
                "org.kde.plasma.brightness"
                "org.kde.plasma.clipboard"
                "org.kde.plasma.notifications"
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
        Engine = "none";
        Theme = "None";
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
  xdg.dataFile."plasma/plasmoids/org.kde.plasma.advanced-weather-widget".source = advancedWeatherWidget;
}
