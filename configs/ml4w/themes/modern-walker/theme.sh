#!/usr/bin/env bash
# Emperor Theme Modern

# Set waybar
echo "/emperor-modern;/emperor-modern/default" > $HOME/.config/emperor/settings/waybar-theme.sh
$HOME/.config/waybar/launch.sh &

# Set nwg-dock-hyprland
echo "modern" > $HOME/.config/emperor/settings/dock-theme
$HOME/.config/nwg-dock-hyprland/launch.sh &

# Set swaync
echo '@import "themes/modern/style.css";' > $HOME/.config/swaync/style.css
swaync-client -rs

# Set launcher
echo 'walker' > $HOME/.config/emperor/settings/launcher

# Set walker theme
echo 'modern' > $HOME/.config/emperor/settings/walker-theme

# Set Window Border
echo -e 'local name = "border-2.lua"\nload_variant(name,"windows")' > $HOME/.config/hypr/conf/window.lua

# Set rofi
echo '* { border-width: 2px; }' > $HOME/.config/emperor/settings/rofi-border.rasi

echo ":: Theme set to Modern"