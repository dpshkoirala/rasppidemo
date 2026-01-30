SUMMARY = "RasppiDemo custom image for Raspberry Pi 4-64"
DESCRIPTION = "A minimal demo image including SSH, networking, and basic utilities for Raspberry Pi 4-64."
LICENSE = "CLOSED"

inherit core-image

# -----------------------------------------------------------------------------
# Packages to include
# -----------------------------------------------------------------------------
# Modern syntax for Kirkstone: IMAGE_INSTALL:append = " package1 package2 ..."
IMAGE_INSTALL:append = " packagegroup-core-ssh-openssh"
IMAGE_INSTALL:append = " iproute2 net-tools ethtool wget curl vim htop less"

# -----------------------------------------------------------------------------
# Enable SSH server at first boot
# -----------------------------------------------------------------------------
# Root login enabled for demo purposes (change password later for security)
EXTRA_USERS_PARAMS = "usermod -P '' root;"

# -----------------------------------------------------------------------------
# Optional: Machine-specific packages (if you want extra RPi4 features)
# Uncomment and add packages if needed
# IMAGE_INSTALL:append:raspberrypi4-64 = " raspberrypi-firmware raspberrypi-userland"

# -----------------------------------------------------------------------------
# Optional: Image features
IMAGE_FEATURES += "ssh-server-openssh"
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# End of file
# -----------------------------------------------------------------------------

