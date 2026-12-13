#!/usr/bin/env bash
# Build userspace Loongnix sysroot from RPMs (no root required).
# Source env.sh first, then run this. Downloads toolchain + GTK3/X11 dev RPMs
# with dnf download and extracts them into $SYSROOT with rpm2cpio+cpio.
set -e
source "$(dirname "$0")/env.sh"

PKGS="gcc gcc-c++ make autoconf automake libtool flex bison cmake m4 \
 python3-devel python3-pip python3-wheel python3-setuptools \
 gtk3-devel glib2-devel atk-devel pango-devel cairo-devel gdk-pixbuf2-devel \
 libX11-devel libXext-devel libSM-devel libICE-devel libXtst-devel libXi-devel \
 libXrandr-devel libXcursor-devel libXinerama-devel libXfixes-devel \
 libXcomposite-devel libXdamage-devel libxkbcommon-devel libepoxy-devel \
 libcloudproviders-devel libwayland-devel wayland-protocols-devel \
 libxshmfence-devel harfbuzz-devel fribidi-devel freetype-devel \
 mesa-libGL-devel mesa-libGLU-devel mesa-libEGL-devel libglvnd-devel \
 libjpeg-devel libpng-devel libtiff-devel zlib-devel expat-devel \
 libsecret-devel gstreamer1-devel gstreamer1-plugins-base-devel \
 libnotify-devel cairo-gobject-devel dbus-devel at-spi2-atk-devel \
 cmake-data cmake-filesystem libstdc++ libstdc++-devel \
 python3-twisted python3-pyOpenSSL python3-cryptography python3-lxml \
 python3-service-identity python3-idna python3-pyasn1 python3-six python3-cffi"

mkdir -p "$BR/rpms" "$SYSROOT"
echo "=== downloading RPMs ==="
for p in $PKGS; do
  dnf download --destdir "$BR/rpms" "$p" >/dev/null 2>&1 && echo "OK $p" || echo "SKIP $p"
done

echo "=== extracting into sysroot ==="
for r in "$BR"/rpms/*.rpm; do
  rpm2cpio "$r" 2>/dev/null | (cd "$SYSROOT" && cpio -idm --quiet 2>/dev/null)
done

# compiler internals: gcc package lacks cc1; symlink the host's (same arch/distro)
BDIR="$SYSROOT/usr/libexec/gcc/loongarch64-loongnix-linux/12"
mkdir -p "$BDIR"
[ -f "$BDIR/cc1" ] || ln -sf /usr/libexec/gcc/loongarch64-loongnix-linux/12/cc1 "$BDIR/cc1"

# python3.11-config wrapper calls an absolute /usr/bin path; rewrite to relative
cat > "$SYSROOT/usr/bin/python3.11-config" <<'EOF'
#!/usr/bin/sh
exec "$(dirname "$0")/python3.11-loongarch64-config" "$@"
EOF
chmod +x "$SYSROOT/usr/bin/python3.11-config"

echo "sysroot ready: $SYSROOT"
