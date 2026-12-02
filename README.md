# Shell

My macOS + Linux shell setup

## Usage

### macOS

- Set your hostname to something unique in `System Settings > General > About > Name`
- Install nix via [the official installer](https://nixos.org/download/) (avoid Determinate Nix)
- Install [Homebrew](https://brew.sh/)
- Run darwin-rebuild:

```bash
sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin/master#darwin-rebuild -- switch --flake github:buurro/shell
```

## Credits

Desktop background — `modules/home-manager/sway/assets/cafe-at-night_00_3840x2160.png`
— is "cafe at night" from [tokyo-night/wallpapers][wp] (`misc/cityscape/`), used
unmodified under the MIT license.

[wp]: https://github.com/tokyo-night/wallpapers/blob/main/misc/cityscape/cafe-at-night_00_3840x2160.png
