{
  lib,
  pkgs,
  inputs,
  ...
}: {
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

  environment.etc."flake-revision".text =
    (inputs.self.rev or inputs.self.dirtyRev or "unknown") + "\n";

  nix.distributedBuilds = true;
  # nix.buildMachines = [{
  #   hostName = "blender";
  #   systems = [ "x86_64-linux" "aarch64-linux" ];
  #   sshUser = "marco";
  # }];
  nixpkgs.config.allowUnfree = true;
  nix.settings.trusted-users = ["root" "marco"];

  nix.channel.enable = false;
  users.users."marco".home = "/Users/marco";
  system.primaryUser = "marco";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "bak";
    users.marco = {
      imports = [../../home-manager/base/default.nix];
      programs.ghostty = {
        enable = true;
        package = null;
        settings = {
          font-family = "MesloLGSDZ Nerd Font";
          font-size = 15;
          cursor-style = "block";
          cursor-style-blink = false;
          cursor-color = "#797787";
          cursor-text = "#FFFFFF";
          shell-integration-features = "no-cursor";
          macos-icon = "custom-style";
          macos-icon-ghost-color = "#AAAAAA";
          macos-icon-screen-color = "#C8A2C8";
          theme = "Catppuccin Macchiato";
          keybind = "shift+enter=text:\\n";
          window-decoration = "auto";
          bell-features = "no-audio";
        };
      };
    };
    extraSpecialArgs = {
      inherit inputs;
    };
  };

  programs.zsh.enable = true;
  programs.zsh.promptInit = "";
  # completion is initialized by oh-my-zsh in the user zshrc; the global
  # compinit here would scan fpath a second time on every shell start
  programs.zsh.enableCompletion = false;
  programs.zsh.enableBashCompletion = false;

  environment.systemPackages = with pkgs; [
    coreutils
    gnumake
    gnused
    nixos-rebuild
    python315
    vim
  ];

  homebrew = {
    enable = true;
    enableZshIntegration = true;
    onActivation.cleanup = lib.mkDefault "uninstall";
    brews = ["mas"];
    masApps = {
      "WireGuard" = 1451685025;
    };
    casks = [
      "1password"
      "1password/tap/1password-cli"
      "ghostty"
      "google-chrome"
      "tailscale-app"
    ];
  };

  fonts = {
    packages = with pkgs; [
      nerd-fonts.meslo-lg
    ];
  };

  system.defaults = {
    trackpad.TrackpadThreeFingerDrag = true;
    trackpad.Clicking = true; # tap to click

    NSGlobalDomain.KeyRepeat = 1;
    NSGlobalDomain.InitialKeyRepeat = 25;
    NSGlobalDomain.AppleKeyboardUIMode = 3; # navigate ui with keyboard
    NSGlobalDomain.AppleShowScrollBars = "WhenScrolling";
    NSGlobalDomain.NSWindowShouldDragOnGesture = true;

    WindowManager.EnableStandardClickToShowDesktop = false;

    dock.autohide = true;
    dock.autohide-delay = 0.01;
    dock.autohide-time-modifier = 0.01;
    dock.show-recents = false;

    finder.AppleShowAllExtensions = true;
    finder.ShowPathbar = true;

    screencapture.location = "~/Pictures/screenshots";
  };

  system.keyboard.enableKeyMapping = true;
  system.keyboard.remapCapsLockToEscape = true;

  security.pam.services.sudo_local.touchIdAuth = true;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 7;
}
