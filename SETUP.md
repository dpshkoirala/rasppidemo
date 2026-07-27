# Yocto Build Environment Setup — Raspberry Pi 4 (Kirkstone)

Recreate the full Yocto Kirkstone build environment for the `rasppidemo` project on any Ubuntu 22.04 build machine.

---

## 1. Install Host Dependencies

```bash
sudo apt update
sudo apt install -y \
  gawk wget git diffstat unzip texinfo gcc build-essential \
  chrpath socat cpio python3 python3-pip python3-pexpect \
  xz-utils debianutils iputils-ping python3-git python3-jinja2 \
  libegl1-mesa libsdl1.2-dev xterm python3-subunit mesa-common-dev \
  zstd liblz4-tool file locales libacl1
```

Set locale (required by Yocto):

```bash
sudo locale-gen en_US.UTF-8
sudo update-locale LANG=en_US.UTF-8
```

---

## 2. Clone Yocto Layers

All layers go under a common `kirkstone/` directory — keep them separate from this repo.

```bash
mkdir -p ~/Development/yocto/kirkstone
cd ~/Development/yocto/kirkstone
```

### 2a. Poky (core Yocto — includes meta, meta-poky, meta-yocto-bsp)

```bash
git clone --branch kirkstone https://git.yoctoproject.org/poky
```

### 2b. meta-raspberrypi

```bash
git clone --branch kirkstone https://git.yoctoproject.org/meta-raspberrypi
```

### 2c. meta-openembedded (meta-oe, meta-networking, meta-python)

```bash
git clone --branch kirkstone https://github.com/openembedded/meta-openembedded
```

### 2d. meta-rasppidemo (this repo's custom layer)

```bash
# Clone this repo (rasppidemo) — contains meta-rasppidemo and build-rasppidemo
git clone <this-repo-url> ~/Development/rasppi/rasppidemo
```

---

## 3. Initialize the Build Environment

```bash
cd ~/Development/yocto/kirkstone/poky
source oe-init-build-env ~/Development/rasppi/rasppidemo/build-rasppidemo
```

This sources Yocto's environment script and drops you into the build directory.

---

## 4. Update bblayers.conf

Edit `build-rasppidemo/conf/bblayers.conf` and set the correct absolute paths for your machine.
Replace the `BBLAYERS` block with:

```bitbake
BBLAYERS ?= " \
  /home/<you>/Development/yocto/kirkstone/poky/meta \
  /home/<you>/Development/yocto/kirkstone/poky/meta-poky \
  /home/<you>/Development/yocto/kirkstone/poky/meta-yocto-bsp \
  /home/<you>/Development/yocto/kirkstone/meta-raspberrypi \
  /home/<you>/Development/yocto/kirkstone/meta-openembedded/meta-oe \
  /home/<you>/Development/yocto/kirkstone/meta-openembedded/meta-networking \
  /home/<you>/Development/yocto/kirkstone/meta-openembedded/meta-python \
  /home/<you>/Development/rasppi/rasppidemo/meta-rasppidemo \
  "
```

> **Note:** `local.conf` is already pre-configured for `MACHINE = "raspberrypi4-64"` and includes OpenSSH, libgpiod, the expander board DTS overlay, and `rm_work` to save disk space.

---

## 5. Build the Flash Image

```bash
# From inside build-rasppidemo/ (or after sourcing oe-init-build-env):
bitbake core-image-base
```

The output image will be at:

```
build-rasppidemo/tmp/deploy/images/raspberrypi4-64/
```

Look for a `.wic.bz2` or `.rootfs.rpi-sdimg` file to flash to an SD card.

---

## 6. Flash the Image

```bash
# Decompress if needed
bzip2 -d <image>.wic.bz2

# Flash (replace /dev/sdX with your SD card device)
sudo dd if=<image>.wic of=/dev/sdX bs=4M conv=fsync status=progress
```

Or use `bmaptool` for faster flashing:

```bash
sudo apt install -y bmap-tools
sudo bmaptool copy <image>.wic.bz2 /dev/sdX
```

---

## Directory Layout (after full setup)

```
~/Development/
├── yocto/kirkstone/
│   ├── poky/                   # Yocto core (meta, meta-poky, meta-yocto-bsp)
│   ├── meta-raspberrypi/       # RPi BSP layer
│   └── meta-openembedded/      # OE layers (meta-oe, meta-networking, meta-python)
└── rasppi/rasppidemo/
    ├── meta-rasppidemo/        # Custom layer (this repo)
    └── build-rasppidemo/       # Build config (bblayers.conf, local.conf)
```

---

## Notes

- Yocto release: **Kirkstone (4.0 LTS)**
- Target machine: **raspberrypi4-64** (64-bit aarch64)
- First build downloads ~10GB of sources and can take 2–6 hours depending on hardware.
- `DL_DIR` and `SSTATE_DIR` can be pointed to a shared location to speed up subsequent builds across machines (see `local.conf` comments).
