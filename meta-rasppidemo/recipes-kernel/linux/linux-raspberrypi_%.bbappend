# Allow this recipe to find files in our layer
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Add our device tree overlay source
SRC_URI += "file://expboard-io.dts"

# Tell Yocto to build and install the overlay
KERNEL_DEVICETREE:append = " overlays/expboard-io.dtbo"

