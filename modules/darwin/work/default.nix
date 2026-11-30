{pkgs, ...}: {
  home-manager.users.marco.home.packages = with pkgs; [
    buildkit
    go
    k3d
    terragrunt
    tilt
  ];
  homebrew = {
    enable = true;
    casks = [
      "slack"
    ];
  };
}
