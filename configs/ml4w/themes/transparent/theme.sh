#!/usr/bin/env bash
# Emperor Theme Glass

# Set waybar
echo "/emperor-transparent-centered;/emperor-transparent-centered/default" > $HOME/.config/emperor/settings/waybar-theme.sh
$HOME/.config/waybar/launch.sh &

# Set nwg-dock-hyprland
echo "transparent" > $HOME/.config/emperor/settings/dock-theme
$HOME/.config/nwg-dock-hyprland/launch.sh &

# Set swaync
echo '@import "themes/glass/style.css";' > $HOME/.config/swaync/style.css
swaync-client -rs

# Set launcher
echo 'rofi' > $HOME/.config/emperor/settings/launcher

# Set walker theme
echo 'glass' > $HOME/.config/emperor/settings/walker-theme

# Set Window Border
echo -e 'local name = "transparent.lua"\nload_variant(name,"windows")' > $HOME/.config/hypr/conf/window.lua

# Set rofi
echo '* { border-width: 1px; }' > $HOME/.config/emperor/settings/rofi-border.rasi

echo ":: Theme set to Transparent"