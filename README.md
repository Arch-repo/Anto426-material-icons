# Anto426 Material Icons

Google Material Symbols packaged as a freedesktop icon theme for Arch Linux and the Anto426 rice.

The vendored SVG source is `@material-symbols/svg-300`, licensed Apache-2.0 and based on Google's Material Symbols set.

## Theme

- Theme name: `Anto426-Material`
- Default style: rounded
- Default variant: regular, not filled
- Fallbacks: `Adwaita,breeze,hicolor`

All Google symbol SVGs are installed under `scalable/actions` using their Material Symbols names. Common Linux desktop icon names are mapped through `data/freedesktop-aliases.tsv`.

## Build

```bash
./scripts/build-theme.sh
```

Useful overrides:

```bash
ANTO426_MATERIAL_STYLE=outlined ./scripts/build-theme.sh
ANTO426_MATERIAL_VARIANT=fill ./scripts/build-theme.sh
ANTO426_ICON_FILL='#f6f7fb' ANTO426_ICON_ACCENT='#8ab4f8' ./scripts/build-theme.sh
ANTO426_ICON_OUTPUT_ROOT=/tmp/icons ./scripts/build-theme.sh
```

## Arch Package

```bash
makepkg -si
```

The package installs:

```bash
/usr/share/icons/Anto426-Material
```

Then set the icon theme:

```bash
gsettings set org.gnome.desktop.interface icon-theme Anto426-Material
```

## Update Vendored Icons

```bash
./scripts/update-vendor.sh
./scripts/build-theme.sh
```
