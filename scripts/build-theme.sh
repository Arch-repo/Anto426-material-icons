#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source_dir="$repo_dir/vendor/source"
theme_name="${ANTO426_ICON_THEME:-Anto426-Material}"
output_root="${ANTO426_ICON_OUTPUT_ROOT:-$repo_dir/icons}"
theme_dir="$output_root/$theme_name"
style="${ANTO426_MATERIAL_STYLE:-rounded}"
variant="${ANTO426_MATERIAL_VARIANT:-regular}"

icon_fill="${ANTO426_ICON_FILL:-#f6f7fb}"
tile_surface="${ANTO426_ICON_SURFACE:-#2d3038}"
tile_accent="${ANTO426_ICON_ACCENT:-#8ab4f8}"
tile_select="${ANTO426_ICON_SELECT:-#465064}"
tile_border="${ANTO426_ICON_BORDER:-#6f7788}"

contexts=(actions apps categories devices emblems mimetypes places status)

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

source_svg_for() {
    local symbol="$1"
    local suffix=""

    [[ "$variant" == "fill" ]] && suffix="-fill"
    printf '%s/%s/%s%s.svg\n' "$source_dir" "$style" "$symbol" "$suffix"
}

svg_paths() {
    local source_svg="$1"
    local fill="$2"

    sed -E 's/></>\n</g' "$source_svg" |
        awk -v fill="$fill" '
            /<path[ >]/ {
                gsub(/[[:space:]]fill="[^"]*"/, "")
                sub(/<path/, "<path fill=\"" fill "\"")
                print "    " $0
                found = 1
            }
            END {
                if (!found) exit 1
            }
        '
}

render_glyph() {
    local source_svg="$1"
    local output="$2"
    local paths

    paths="$(svg_paths "$source_svg" "$icon_fill")"
    mkdir -p "$(dirname "$output")"
    cat >"$output" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 -960 960 960">
  <g transform="translate(96 -96) scale(0.8)">
$paths
  </g>
</svg>
EOF
}

render_tile() {
    local source_svg="$1"
    local output="$2"
    local paths

    paths="$(svg_paths "$source_svg" "$icon_fill")"
    mkdir -p "$(dirname "$output")"
    cat >"$output" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 -960 960 960">
  <rect x="64" y="-896" width="832" height="832" rx="248" fill="$tile_surface"/>
  <rect x="64" y="-896" width="832" height="832" rx="248" fill="none" stroke="$tile_border" stroke-width="18" opacity="0.58"/>
  <circle cx="700" cy="-720" r="172" fill="$tile_accent" opacity="0.24"/>
  <path d="M96-216C168-116 298-64 460-64c206 0 364-86 432-236v236H96v-152Z" fill="$tile_select" opacity="0.34"/>
  <g transform="translate(120 -120) scale(0.75)">
$paths
  </g>
</svg>
EOF
}

write_index() {
    cat >"$theme_dir/index.theme" <<EOF
[Icon Theme]
Name=$theme_name
Comment=Google Material Symbols icon theme for Anto426
Inherits=Adwaita,breeze,hicolor
Directories=scalable/actions,scalable/apps,scalable/categories,scalable/devices,scalable/emblems,scalable/mimetypes,scalable/places,scalable/status

[scalable/actions]
Context=Actions
Type=Scalable
Size=64
MinSize=16
MaxSize=256

[scalable/apps]
Context=Applications
Type=Scalable
Size=64
MinSize=16
MaxSize=256

[scalable/categories]
Context=Categories
Type=Scalable
Size=64
MinSize=16
MaxSize=256

[scalable/devices]
Context=Devices
Type=Scalable
Size=64
MinSize=16
MaxSize=256

[scalable/emblems]
Context=Emblems
Type=Scalable
Size=64
MinSize=16
MaxSize=256

[scalable/mimetypes]
Context=MimeTypes
Type=Scalable
Size=64
MinSize=16
MaxSize=256

[scalable/places]
Context=Places
Type=Scalable
Size=64
MinSize=16
MaxSize=256

[scalable/status]
Context=Status
Type=Scalable
Size=64
MinSize=16
MaxSize=256
EOF
}

install_aliases() {
    local context icon_name symbol mode source_svg output

    while IFS=$'\t' read -r context icon_name symbol mode; do
        [[ -n "${context:-}" && "${context:0:1}" != "#" ]] || continue
        source_svg="$(source_svg_for "$symbol")"
        [[ -f "$source_svg" ]] || continue
        output="$theme_dir/scalable/$context/$icon_name.svg"
        mkdir -p "$(dirname "$output")"
        if [[ "$mode" == "tile" ]]; then
            render_tile "$source_svg" "$output"
        else
            render_glyph "$source_svg" "$output"
        fi
    done <"$repo_dir/data/freedesktop-aliases.tsv"
}

build_theme() {
    local context source_svg icon_name output

    [[ -d "$source_dir/$style" ]] || die "missing source style: $source_dir/$style"
    [[ "$variant" == "regular" || "$variant" == "fill" ]] || die "variant must be regular or fill"

    rm -rf "$theme_dir"
    for context in "${contexts[@]}"; do
        mkdir -p "$theme_dir/scalable/$context"
    done

    write_index

    while IFS= read -r -d '' source_svg; do
        icon_name="$(basename "$source_svg" .svg)"
        icon_name="${icon_name%-fill}"
        output="$theme_dir/scalable/actions/$icon_name.svg"
        render_glyph "$source_svg" "$output"
    done < <(
        if [[ "$variant" == "fill" ]]; then
            find "$source_dir/$style" -maxdepth 1 -type f -name '*-fill.svg' -print0 | sort -z
        else
            find "$source_dir/$style" -maxdepth 1 -type f -name '*.svg' ! -name '*-fill.svg' -print0 | sort -z
        fi
    )

    install_aliases

    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -q -f "$theme_dir" >/dev/null 2>&1 || true
    fi
}

build_theme
printf 'built %s at %s from %s/%s (%s)\n' "$theme_name" "$theme_dir" "$source_dir" "$style" "$variant"
