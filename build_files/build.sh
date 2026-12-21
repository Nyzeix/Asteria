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
    ashbuk/Hyprland-Fedora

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
# HYPRLAND_PACKAGES=(
#     hyprland
#     xdg-desktop-portal-hyprland
#     xdg-desktop-portal-gtk
    
# )

# CAELESTIA_PACKAGES=(
#     quickshell-git
#     caelestia-shell
#     caelestia-cli
#     qtengine
# )

HYPRLAND_PACKAGES=(
    'hyprland-0:0.57.2-4.fc45.x86_64'
    'xdg-desktop-portal-hyprland-0:1.5.0-2.fc45.x86_64'
    xdg-desktop-portal-gtk
)

CAELESTIA_PACKAGES=(
    'quickshell-git-0:0.3.2^879.git9b0f339-1.fc45.x86_64'
    'caelestia-shell-0:2.5.0-1.fc45.x86_64'
    'caelestia-cli-0:1.1.4-1.fc45.noarch'
    'qtengine-0:0.2.4-1.fc45.x86_64'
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

# Swap Xwayland packages
# WARNING: Could break some Xwayland-dependent applications
# dnf5 -y swap terra-xorg-x11-server-Xwayland xorg-x11-server-Xwayland

# Mandatory packages installation, stop when failed
dnf5 --disable-repo='coprdep:*' install -y "${PACKAGES[@]}"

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

rm -rf /run/dnf /var/lib/dnf/repos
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