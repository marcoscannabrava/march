#!/bin/bash

CUR_DIR="$(dirname "$(readlink -f "$0")")"
PARENT_DIR="$(dirname "$CUR_DIR")"
source "$PARENT_DIR/utils.sh"

LOGO="$PARENT_DIR/branding/logo.png"
LOGO_QML="$PARENT_DIR/branding/Logo.qml"
THEME_DIR=/usr/share/plymouth/themes/omarchy
SPLASH_UI_LOGO=/usr/share/omarchy/default/splash/ui/Logo.qml
SHUTDOWN_LOGIN_PNG=/var/lib/omarchy/login/shutdown.png
SHUTDOWN_THEME_PNG="$THEME_DIR/shutdown.png"

ensure_sudo_link() {
    local src="$1" target="$2" label="$3"
    if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(readlink -f "$src")" ]; then
        log_yellow "$label already linked."
        return 0
    fi
    if [ -f "$target" ] && [ ! -L "$target" ] && [ ! -f "${target}.bkp" ]; then
        sudo mv "$target" "${target}.bkp"
    fi
    if sudo ln -sfn "$src" "$target"; then
        log_green "$label linked."
    else
        log_red "Failed to link $label."
    fi
}

# The omarchy package resets this theme on update.
if [ -f "$THEME_DIR/logo.png" ] && [ ! -f "$THEME_DIR/logo.png.bkp" ]; then
    sudo mv "$THEME_DIR/logo.png" "$THEME_DIR/logo.png.bkp"
fi

logo_installed=false
cmp -s "$LOGO" "$THEME_DIR/logo.png" && logo_installed=true

if [ "$logo_installed" = true ]; then
    log_yellow "Splash logo already installed."
else
    sudo cp "$LOGO" "$THEME_DIR/logo.png"
    log_green "Splash logo installed."
fi

# Override Omarchy's QML startup-cover logo and Plymouth shutdown icons.
ensure_sudo_link "$LOGO_QML" "$SPLASH_UI_LOGO" "Startup cover Logo.qml"
ensure_sudo_link "$LOGO" "$SHUTDOWN_LOGIN_PNG" "Login shutdown.png"
ensure_sudo_link "$LOGO" "$SHUTDOWN_THEME_PNG" "Plymouth shutdown.png"

# Plymouth reads the theme from the initramfs, so the boot
# password screen keeps the old logo until the image is rebuilt.
if [ "$logo_installed" = true ]; then
    log_yellow "Boot image already has the logo."
elif ! command -v limine-mkinitcpio > /dev/null; then
    log_red "limine-mkinitcpio missing. Rebuild the initramfs by hand."
elif sudo limine-mkinitcpio; then
    log_green "Boot image rebuilt with the logo."
else
    log_red "Boot image rebuild failed."
fi
