#!/bin/bash

# Switch Alacritty themes based on GNOME DE dark/light mode settings

# My alacritty theme paths for dark/light modes
DARK_THEME="$HOME/.config/alacritty/themes/themes/tomorrow_night.toml"
LIGHT_THEME="$HOME/.config/alacritty/themes/themes/ashes_light.toml"
CURRENT_THEME="$HOME/.config/alacritty/themes/current_theme.toml"

# Function to update the theme
update_theme() {
    THEME=$(gsettings get org.gnome.desktop.interface color-scheme)

    # GNOME 42+ uses 'prefer-dark' for dark mode, 'default' or 'prefer-light' for light
    if [[ "$THEME" == *'prefer-dark'* ]]; then
        echo "Switching to Dark Theme"
        ln -sf "$DARK_THEME" "$CURRENT_THEME"
    else
        echo "Switching to Light Theme"
        ln -sf "$LIGHT_THEME" "$CURRENT_THEME"
    fi

    # Touch the config file to ensure Alacritty reloads
    touch "$CURRENT_THEME"
}

# Run once on startup to sync state
update_theme

# Monitor for changes
gsettings monitor org.gnome.desktop.interface color-scheme | while read -r line; do
    update_theme
done
