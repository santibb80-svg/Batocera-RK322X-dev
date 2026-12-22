################################################################################
#
# rk322x-firmware (same files as Lakka-RK322x rockchip-firmware)
#
################################################################################

RK322X_FIRMWARE_VERSION = 84f2356cf510319665874daf29df9ad8a94ac7e4
RK322X_FIRMWARE_SITE = $(call github,ilmich,rkbin,$(RK322X_FIRMWARE_VERSION))

# install after linux-firmware so these files take precedence
ifeq ($(BR2_PACKAGE_ALLLINUXFIRMWARES),y)
RK322X_FIRMWARE_DEPENDENCIES += alllinuxfirmwares
endif

RK322X_FIRMWARE_DIR = $(TARGET_DIR)/lib/firmware

define RK322X_FIRMWARE_INSTALL_TARGET_CMDS
    mkdir -p $(RK322X_FIRMWARE_DIR)/rtl_bt $(RK322X_FIRMWARE_DIR)/brcm
    cp $(@D)/firmware/wifi/ssv6051-sw.bin $(@D)/firmware/wifi/eagle_fw_*_v19.bin \
       $(RK322X_FIRMWARE_DIR)/
    # cfg de Armbian (firmware_path=/lib/firmware/, p2p desactivado) en lugar del de
    # rkbin, que apunta a /vendor/etc/firmware (Android) y deja P2P activo
    $(INSTALL) -D -m 0644 $(RK322X_FIRMWARE_PKGDIR)/ssv6051-wifi.cfg \
        $(RK322X_FIRMWARE_DIR)/ssv6051-wifi.cfg
    cp $(@D)/firmware/wifi/brcmfmac43342-sdio.bin $(@D)/firmware/wifi/brcmfmac43342-sdio.txt \
       $(RK322X_FIRMWARE_DIR)/brcm/
    cp $(@D)/firmware/bluetooth/rtl8723cs_xx_*.bin $(RK322X_FIRMWARE_DIR)/rtl_bt/
    # /data only exists on Android: keep the generated MAC in /userdata
    $(SED) 's|^mac_output_path[[:space:]]*=.*|mac_output_path = /userdata/system/ssv-wifi-mac|' \
        $(RK322X_FIRMWARE_DIR)/ssv6051-wifi.cfg
endef

$(eval $(generic-package))
