# Allow this recipe to find files in our layer
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Add our device tree overlay source
SRC_URI += "file://expboard-io.dts"

# Tell Yocto to build and install the overlay
KERNEL_DEVICETREE:append = " overlays/expboard-io.dtbo"

do_configure:append() {
    install -m 0644 ${WORKDIR}/expboard-io.dts ${S}/arch/arm/boot/dts/overlays/expboard-io-overlay.dts
    install -m 0644 ${WORKDIR}/expboard-io.dts ${S}/arch/arm64/boot/dts/overlays/expboard-io-overlay.dts

    if ! grep -q 'expboard-io.dtbo' ${S}/arch/arm/boot/dts/overlays/Makefile; then
        sed -i '/^targets += dtbs dtbs_install/i dtbo-$(CONFIG_ARCH_BCM2835) += expboard-io.dtbo' ${S}/arch/arm/boot/dts/overlays/Makefile
    fi

    if ! grep -q 'expboard-io.dtbo' ${S}/arch/arm64/boot/dts/overlays/Makefile; then
        sed -i '/^targets += dtbs dtbs_install/i dtbo-$(CONFIG_ARCH_BCM2835) += expboard-io.dtbo' ${S}/arch/arm64/boot/dts/overlays/Makefile
    fi
}
