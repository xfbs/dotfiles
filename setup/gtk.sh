#!/usr/bin/env bash
# GTK 4 and libadwaita development, and headless UI testing.
#
# One package per entry, overrides for platforms where it differs, see
# package_install in lib.sh. FreeBSD and Homebrew ship headers with the main
# package, so they get the library itself instead of a -devel/-dev package.
#
# Running UI tests without a desktop session:
#
#     dbus-run-session -- xvfb-run -a cargo test         # X11 backend
#     mutter --headless --virtual-monitor 1280x800       # Wayland, GNOME
#
# (mutter's flags change between releases: check `mutter --help`.)

. "$(dirname "$0")/lib.sh"

packages=(
    # libraries
    cairo-devel,debian=libcairo2-dev,freebsd=cairo,brew=cairo
    gtk4-devel,debian=libgtk-4-dev,freebsd=gtk4,brew=gtk4
    gtksourceview5-devel,debian=libgtksourceview-5-dev,freebsd=gtksourceview5,brew=gtksourceview5
    libadwaita-devel,debian=libadwaita-1-dev,freebsd=libadwaita,brew=libadwaita

    # headless UI testing. macOS draws natively, without X11 or Wayland
    dbus-daemon,debian=dbus,freebsd=dbus,brew=-  # GTK expects a session bus
    mutter,freebsd=-,brew=-
    xorg-x11-server-Xvfb,debian=xvfb,freebsd=xorg-vfbserver,brew=-
)

package_install "${packages[@]}"
