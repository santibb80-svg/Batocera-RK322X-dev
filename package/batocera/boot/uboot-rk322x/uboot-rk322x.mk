################################################################################
#
# uboot-rk322x (same sources and layout as Lakka-RK322x)
#
################################################################################

UBOOT_RK322X_VERSION = 2025.07
UBOOT_RK322X_SITE = $(call github,u-boot,u-boot,v$(UBOOT_RK322X_VERSION))
UBOOT_RK322X_LICENSE = GPL-2.0+
UBOOT_RK322X_LICENSE_FILES = Licenses/README
UBOOT_RK322X_INSTALL_IMAGES = YES

UBOOT_RK322X_RKBIN_COMMIT = 84f2356cf510319665874daf29df9ad8a94ac7e4
UBOOT_RK322X_EXTRA_DOWNLOADS = \
    https://github.com/ilmich/rkbin/archive/$(UBOOT_RK322X_RKBIN_COMMIT)/rkbin-$(UBOOT_RK322X_RKBIN_COMMIT).tar.gz

UBOOT_RK322X_DEPENDENCIES = host-pkgconf host-openssl host-bison host-flex

define UBOOT_RK322X_EXTRACT_RKBIN
    mkdir -p $(@D)/rkbin
    $(TAR) -xf $(UBOOT_RK322X_DL_DIR)/rkbin-$(UBOOT_RK322X_RKBIN_COMMIT).tar.gz \
        -C $(@D)/rkbin --strip-components=1
endef
UBOOT_RK322X_POST_EXTRACT_HOOKS += UBOOT_RK322X_EXTRACT_RKBIN

UBOOT_RK322X_MAKE_OPTS = \
    ARCH=arm \
    CROSS_COMPILE="$(TARGET_CROSS)" \
    HOSTCC="$(HOSTCC)" \
    HOSTCFLAGS="$(HOST_CFLAGS)" \
    HOSTLDFLAGS="$(HOST_LDFLAGS)" \
    NO_PYTHON=1

UBOOT_RK322X_BLOBS = $(@D)/rkbin/rk32

define UBOOT_RK322X_CONFIGURE_CMDS
    cat $(UBOOT_RK322X_PKGDIR)/uboot.config.fragment >> $(@D)/configs/box-rk322x_defconfig
    $(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(UBOOT_RK322X_MAKE_OPTS) box-rk322x_defconfig
endef

define UBOOT_RK322X_BUILD_CMDS
    $(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(UBOOT_RK322X_MAKE_OPTS) u-boot-dtb.bin tools
    $(@D)/tools/mkimage -n rk322x -T rksd \
        -d $(UBOOT_RK322X_BLOBS)/rk322x_ddr_330MHz_v1.11.bin:$(UBOOT_RK322X_BLOBS)/rk322x_miniloader_v2.56.bin \
        $(@D)/idbloader.img
    $(@D)/rkbin/tools/loaderimage --pack --uboot $(@D)/u-boot-dtb.bin \
        $(@D)/uboot.img 0x61000000
    $(@D)/rkbin/tools/loaderimage --pack --trustos \
        $(UBOOT_RK322X_BLOBS)/rk3228_tee_ta-51.1.0-333-gc9d95d1.bin \
        $(@D)/trust.img 0x68400000
endef

define UBOOT_RK322X_INSTALL_IMAGES_CMDS
    $(INSTALL) -D -m 0644 $(@D)/idbloader.img $(BINARIES_DIR)/uboot-rk322x/idbloader.img
    $(INSTALL) -D -m 0644 $(@D)/uboot.img $(BINARIES_DIR)/uboot-rk322x/uboot.img
    $(INSTALL) -D -m 0644 $(@D)/trust.img $(BINARIES_DIR)/uboot-rk322x/trust.img
endef

$(eval $(generic-package))
