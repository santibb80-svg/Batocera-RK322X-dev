################################################################################
#
# ssv6x5x
#
################################################################################

# Version: d0c7c5a, Merge pull request #8 (fix-pmf-mfp-capable)
SSV6X5X_VERSION = d0c7c5a966e520ece255e5b4d68d1c744e957c3e
SSV6X5X_SITE = $(call github,cdhigh,armbian_sv6256p,$(SSV6X5X_VERSION))
# the sources declare "Dual BSD/GPL" (a GPL-3.0 text is shipped as LICENSE)
SSV6X5X_LICENSE = Dual BSD/GPL
SSV6X5X_LICENSE_FILES = LICENSE

SSV6X5X_MODULE_MAKE_OPTS = CONFIG_SSV6X5X=m

define SSV6X5X_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_NET)
	$(call KCONFIG_ENABLE_OPT,CONFIG_WIRELESS)
	$(call KCONFIG_ENABLE_OPT,CONFIG_CFG80211)
	$(call KCONFIG_ENABLE_OPT,CONFIG_MAC80211)
	$(call KCONFIG_ENABLE_OPT,CONFIG_MMC)
endef

# Firmware. When the chip has no valid e-fuse MAC the driver would use one
# fixed address for every box (mode 0) or write it to the Android-only
# /data (mode 2): keep a random one in /userdata instead.
define SSV6X5X_INSTALL_FIRMWARE
	$(INSTALL) -D -m 0644 $(@D)/ssv6x5x-sw.bin \
		$(TARGET_DIR)/lib/firmware/ssv6x5x-sw.bin
	$(INSTALL) -D -m 0644 $(@D)/ssv6x5x-wifi.cfg \
		$(TARGET_DIR)/lib/firmware/ssv6x5x-wifi.cfg
	$(SED) 's|^#\?[[:space:]]*mac_address_mode[[:space:]]*=.*|mac_address_mode = 2|' \
		-e 's|^#\?[[:space:]]*mac_output_path[[:space:]]*=.*|mac_output_path = /userdata/system/ssv-wifi-mac|' \
		$(TARGET_DIR)/lib/firmware/ssv6x5x-wifi.cfg
endef
SSV6X5X_POST_INSTALL_TARGET_HOOKS += SSV6X5X_INSTALL_FIRMWARE

$(eval $(kernel-module))
$(eval $(generic-package))
