#!/bin/bash

# ==============================================================================
# TRUE MaXX Interactive Desktop (SGI/IRIX) Pre-Installer for Debian/Ubuntu
# Designed for x86_64 architectures (Intel/AMD).
# Prepares the OS, dependencies, fonts, GPU drivers and XDM login manager.
# ==============================================================================

# 1. Privilege & Architecture Checks
if [ "$EUID" -ne 0 ]; then
  echo "[ERROR] This script must be run as root. Please use sudo."
  exit 1
fi

ARCH=$(uname -m)
if [ "$ARCH" != "x86_64" ]; then
    echo "[ERROR] MaXX Desktop requires an x86_64 architecture (Intel/AMD)."
    echo "Your system is detected as: $ARCH. Installation aborted."
    exit 1
fi

# ==============================================================================
# INTERACTIVE UI (whiptail)
# ==============================================================================

# Disclaimer / Acceptance
if ! whiptail --title "MaXX Desktop OS Preparer" --yesno "WARNING: This script will modify system configurations, install X11 libraries, and change the login manager to XDM.\n\nIt is designed for fresh minimal Debian/Ubuntu x86_64 installs.\n\nDo you want to proceed?" 14 70; then
    echo "Installation aborted by user."
    exit 0
fi

# Prompt for Username
TARGET_USER=$(whiptail --title "Target User Setup" --inputbox "Enter the main non-root username that will use MaXX Desktop (e.g., sgi):" 10 60 "sgi" 3>&1 1>&2 2>&3)
if [ $? -ne 0 ] || [ -z "$TARGET_USER" ]; then
    echo "Installation aborted."
    exit 0
fi

# Sanitize input to remove hidden PuTTY/SSH carriage returns and spaces
TARGET_USER=$(echo "$TARGET_USER" | tr -d '\r\n ')

# Verify user exists
if ! id "$TARGET_USER" &>/dev/null; then
    whiptail --title "Error" --msgbox "User '$TARGET_USER' does not exist!\nPlease create the user first using 'adduser $TARGET_USER' before running this script." 10 60
    exit 1
fi

# Prompt for Keyboard Layout
KB_LAYOUT=$(whiptail --title "Keyboard Layout" --menu "Choose your primary keyboard layout:" 15 60 6 \
"us" "United States" \
"ch" "Switzerland" \
"fr" "France" \
"de" "Germany" \
"gb" "United Kingdom" 3>&1 1>&2 2>&3)
if [ $? -ne 0 ] || [ -z "$KB_LAYOUT" ]; then
    echo "Installation aborted."
    exit 0
fi

DEFAULT_VARIANT=""
if [ "$KB_LAYOUT" = "ch" ]; then
    DEFAULT_VARIANT="fr"
fi

KB_VARIANT=$(whiptail --title "Keyboard Variant" --inputbox "Enter the keyboard variant (e.g., 'fr' for Swiss-French). Leave empty if not needed:" 10 60 "$DEFAULT_VARIANT" 3>&1 1>&2 2>&3)
if [ $? -ne 0 ]; then
    echo "Installation aborted."
    exit 0
fi

# Prompt for GPU Driver
GPU_CHOICE=$(whiptail --title "Graphics Driver Selection" --menu "Select your graphics hardware (Crucial for MaXX 3D OpenGL performance):" 15 70 2 \
"INTEL" "Intel Integrated Graphics (e.g., HD 2000)" \
"NVIDIA" "NVIDIA Dedicated GPU (e.g., GT 520)" 3>&1 1>&2 2>&3)
if [ $? -ne 0 ] || [ -z "$GPU_CHOICE" ]; then
    echo "Installation aborted."
    exit 0
fi

# ==============================================================================
# CORE INSTALLATION & CONFIGURATION
# ==============================================================================

SGI_TEAL="#395673"
LOGO_URL="https://blogs.ubc.ca/mayo615/files/2012/11/SGI_3Dlogo1.jpg"
LOGO_PATH="/etc/X11/xdm/sgi_logo.xpm"

clear 
echo "================================================================="
echo " Starting OS Preparation for MaXX Interactive Desktop..."
echo " Target User: $TARGET_USER"
echo " Keyboard: $KB_LAYOUT $KB_VARIANT"
echo " Graphics: $GPU_CHOICE"
echo "================================================================="

echo "[1/6] Updating repositories and installing MaXX dependencies..."
export DEBIAN_FRONTEND=noninteractive

# Pre-configure XDM
echo "xdm shared/default-x-display-manager select xdm" | debconf-set-selections

# Base packages for MaXX
APT_PACKAGES="xserver-xorg x11-xserver-utils xterm xserver-xorg-input-all xdm imagemagick wget curl rsync cpp x11-apps x11-session-utils x11-xfs-utils xfonts-100dpi xfonts-75dpi xfonts-base xfonts-scalable motif-clients libmotif-dev mesa-utils xscreensaver-gl-extra xscreensaver-data-extra xosview xcalc"

# Append specific GPU drivers
if [ "$GPU_CHOICE" = "INTEL" ]; then
    APT_PACKAGES="$APT_PACKAGES xserver-xorg-video-intel"
elif [ "$GPU_CHOICE" = "NVIDIA" ]; then
    # Using 'nouveau' for robust legacy Fermi (GT 520) support on modern kernels
    APT_PACKAGES="$APT_PACKAGES xserver-xorg-video-nouveau"
fi

apt-get update -qq
apt-get install -y -qq $APT_PACKAGES

echo "[2/6] Configuring X11 Server for Legacy 75/100dpi Fonts (Crucial for MaXX)..."
FONT_CONF_DIR="/etc/X11/xorg.conf.d"
FONT_CONF_FILE="$FONT_CONF_DIR/10-fonts.conf"

mkdir -p "$FONT_CONF_DIR"
cat <<EOF > "$FONT_CONF_FILE"
Section "Files"
    FontPath "/usr/share/fonts/X11/100dpi/"
    FontPath "/usr/share/fonts/X11/75dpi/"
    FontPath "/usr/share/fonts/X11/misc/"
    FontPath "/usr/share/fonts/X11/Type1/"
EndSection
EOF

echo "[3/6] Preparing MaXX Desktop Directory Structure..."
MAXX_DIR="/opt/MaXX"
mkdir -p "$MAXX_DIR"
chown -R "$TARGET_USER:$TARGET_USER" "$MAXX_DIR"

echo "[4/6] Customizing XDM Login Screen (IRIX Style)..."
XSETUP_FILE="/etc/X11/xdm/Xsetup"
sed -i '/xsetroot -solid/d' "$XSETUP_FILE"
sed -i '/setxkbmap/d' "$XSETUP_FILE"

echo "xsetroot -solid \"$SGI_TEAL\"" >> "$XSETUP_FILE"
if [ -z "$KB_VARIANT" ]; then
    echo "setxkbmap -layout $KB_LAYOUT" >> "$XSETUP_FILE"
else
    echo "setxkbmap -layout $KB_LAYOUT -variant $KB_VARIANT" >> "$XSETUP_FILE"
fi

XRES_FILE="/etc/X11/xdm/Xresources"
sed -i 's/.*xlogin\*greeting:.*/xlogin*greeting: Welcome to IRIX/' "$XRES_FILE"
sed -i 's/.*xlogin\*background:.*/xlogin*background: #cccccc/' "$XRES_FILE"
sed -i 's/.*xlogin\*foreground:.*/xlogin*foreground: black/' "$XRES_FILE"

if wget -q --timeout=10 -O /tmp/sgi_logo.jpg "$LOGO_URL"; then
    convert /tmp/sgi_logo.jpg -resize 130x130 /tmp/sgi_logo.xpm
    cp /tmp/sgi_logo.xpm "$LOGO_PATH"
    sed -i "s|.*xlogin\*logoFileName:.*|xlogin*logoFileName: $LOGO_PATH|" "$XRES_FILE"
else
    sed -i 's/.*xlogin\*logoFileName:.*/xlogin*logoFileName: /' "$XRES_FILE"
fi

echo "[5/6] Setting up Smart X session for user $TARGET_USER..."
USER_HOME=$(eval echo "~$TARGET_USER")
XSESSION_FILE="$USER_HOME/.xsession"

# Smart session: Launches MaXX if installed, otherwise opens a fallback xterm
cat <<EOF > "$XSESSION_FILE"
#!/bin/bash
if [ -x /opt/MaXX/bin/startmaxx ]; then
    export SGI_ABI=2
    exec /opt/MaXX/bin/startmaxx
else
    exec xterm -geometry 80x24+50+50 -bg black -fg white -e "echo 'MaXX Desktop not found in /opt/MaXX/bin/startmaxx.'; echo 'Please download and install MaXX binaries.'; bash"
fi
EOF
chmod +x "$XSESSION_FILE"
chown "$TARGET_USER:$TARGET_USER" "$XSESSION_FILE"

echo "[6/6] Cleaning up..."
apt-get autoremove -y -qq
rm -f /tmp/sgi_logo.*

echo "================================================================="
echo " OS PREPARATION COMPLETE!"
echo " "
echo " Next steps to finish your MaXX Desktop Installation:"
echo " 1. Log in via XDM (The system will restart XDM now)."
echo " 2. If MaXX is not installed, a black terminal will appear."
echo " 3. Download the official MaXX Desktop tarball from their site."
echo " 4. Extract it to /opt/MaXX and run their installer script."
echo "================================================================="

systemctl restart xdm
