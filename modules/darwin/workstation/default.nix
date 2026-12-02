{
  nix.gc.automatic = false;

  homebrew = {
    onActivation.cleanup = "none";
    masApps = {
      "1Password for Safari" = 1569813296;
      "Magnet" = 441258766;
      "Microsoft Excel" = 462058435;
      "Microsoft Word" = 462054704;
      "Speedtest by Ookla" = 1153157709;
      "Telegram" = 747648890;
    };
    casks = [
      "appcleaner"
      "audacity"
      "dbeaver-community"
      "discord"
      "firefox"
      "iina"
      "jellyfin-media-player"
      "mac-mouse-fix"
      "marta"
      "monitorcontrol"
      "notion"
      "postico"
      "raspberry-pi-imager"
      "raycast"
      "spotify"
      "visual-studio-code"
      "zed"
    ];
  };
}
