#!/usr/bin/env bash
#                                      __   
#   ___ ____ ___ _  ___ __ _  ___  ___/ /__ 
#  / _ `/ _ `/  ' \/ -_)  ' \/ _ \/ _  / -_)
#  \_, /\_,_/_/_/_/\__/_/_/_/\___/\_,_/\__/ 
# /___/                                     
# 


emperor_cache_folder="$HOME/.cache/emperor/hyprland-dotfiles"

# Notifications
source "$HOME/.config/emperor/scripts/emperor-notification-handler"
APP_NAME="System"
NOTIFICATION_ICON="joystick"

if [ -f $HOME/.config/emperor/settings/gamemode-enabled ]; then
  if [ -f $emperor_cache_folder/restart-wpauto ]; then
    rm $emperor_cache_folder/restart-wpauto
    $HOME/.config/emperor/scripts/emperor-wallpaper-automation &
  fi
  hyprctl reload
  rm $HOME/.config/emperor/settings/gamemode-enabled
  notify_user --a "${APP_NAME}" \
            --i "${NOTIFICATION_ICON}" \
            --s "Gamemode deactivated" \
            --m "Animations and blur are now enabled."
else
  if [ -f $emperor_cache_folder/wallpaper-automation ]; then
    touch $emperor_cache_folder/restart-wpauto
    $HOME/.config/emperor/scripts/emperor-wallpaper-automation
  fi
  hyprctl eval "activate_gamemode()"
  touch $HOME/.config/emperor/settings/gamemode-enabled
  notify_user --a "${APP_NAME}" \
          --i "${NOTIFICATION_ICON}" \
          --s "Gamemode activated" \
          --m "Animations and blur are now disabled."
fi