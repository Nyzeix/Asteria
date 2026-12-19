#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

# Log function operation
ilog() {
    echo "[INFO] $1"
}
wlog() {
    echo "[WARN] $1"
}

# ==============================================================================
# Repositories
# ==============================================================================

ilog "Enabling COPR repositories"
COPR_REPOS=(
    # Hyprland
    lionheartp/Hyprland

    # Caelestia dependencies
    errornointernet/quickshell
    celestelove/libcava
    celestelove/app2unit
    brycensranch/gpu-screen-recorder-git

    # Caelestia
    celestelove/caelestia
)

for repo in "${COPR_REPOS[@]}"; do
    ilog "Enabling COPR repository: $repo"
    dnf5 -y copr enable "$repo"
done



# ==============================================================================
# Desktop Environment
# ==============================================================================
HYPRLAND_PACKAGES=(
    hyprland
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    
)

CAELESTIA_PACKAGES=(
    quickshell-git
    caelestia-shell
    caelestia-cli
    qtengine
)

PACKAGES=(
    "${HYPRLAND_PACKAGES[@]}"
    "${CAELESTIA_PACKAGES[@]}"
    kitty
    zsh
)

OPTIONAL_PACKAGES=(
    btop
    fastfetch
)

# Mandatory packages installation, stop when failed
dnf5 install -y "${PACKAGES[@]}"

# Optional packages installation, continue on failure
for package in "${OPTIONAL_PACKAGES[@]}"; do
    if ! dnf5 -y install "$package"; then
        wlog "Failed to install package $package"
    fi
done

# ==============================================================================
# Cleanup
# ==============================================================================

for repo in "${COPR_REPOS[@]}"; do
    ilog "Disabling COPR repository: $repo"
    dnf5 -y copr disable "$repo"
done

# ==============================================================================
# Tests
# ==============================================================================
rpm -q caelestia-shell
rpm -q caelestia-cli
rpm -q quickshell-git

test -f /etc/xdg/quickshell/caelestia/shell.qml
test -x /usr/bin/Hyprland
test -f /usr/share/wayland-sessions/hyprland.desktop
test -f /usr/share/xdg-desktop-portal/hyprland-portals.conf