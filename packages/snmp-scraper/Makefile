include $(TOPDIR)/rules.mk

PKG_NAME:=snmp-scraper
PKG_VERSION:=1.0.0
PKG_RELEASE:=1

PKG_LICENSE:=GPL-2.0-only
PKG_MAINTAINER:=Perry Melange <isprotejesvalakta@gmail.com>

include $(INCLUDE_DIR)/package.mk

define Package/snmp-scraper
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Profile-driven SNMP scraper, discovery, and live monitor
  DEPENDS:=+ucode +ucode-mod-rtnl +ucode-mod-snmp-client
  PKGARCH:=all
endef

define Package/snmp-scraper/description
  Profile-driven SNMP telemetry scraper, local subnet SNMP discovery tool,
  and live terminal monitor for OpenWrt routers.
endef

define Build/Compile
	true
endef

define Package/snmp-scraper/install
	$(INSTALL_DIR) $(1)/usr/share/ucode/snmp-scraper
	$(INSTALL_DATA) ./files/snmp-scraper.uc $(1)/usr/share/ucode/snmp-scraper.uc
	$(INSTALL_DATA) ./files/snmp-scraper/metadata.uc $(1)/usr/share/ucode/snmp-scraper/metadata.uc
	$(INSTALL_DATA) ./files/snmp-scraper/tracker.uc $(1)/usr/share/ucode/snmp-scraper/tracker.uc
	$(INSTALL_DATA) ./files/snmp-scraper/ui.uc $(1)/usr/share/ucode/snmp-scraper/ui.uc

	$(INSTALL_DIR) $(1)/etc/snmp-scraper
	$(INSTALL_DATA) ./files/profiles/*.json $(1)/etc/snmp-scraper/

	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) ./files/bin/snmpscrape $(1)/usr/bin/snmpscrape
	$(INSTALL_BIN) ./files/bin/snmpdiscover $(1)/usr/bin/snmpdiscover
	$(INSTALL_BIN) ./files/bin/snmpmon $(1)/usr/bin/snmpmon
endef

$(eval $(call BuildPackage,snmp-scraper))
