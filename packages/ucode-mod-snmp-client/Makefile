include $(TOPDIR)/rules.mk

PKG_NAME:=ucode-mod-snmp-client
PKG_VERSION:=1.0.0
PKG_RELEASE:=1

PKG_LICENSE:=GPL-2.0-only
PKG_MAINTAINER:=Perry Melange <isprotejesvalkata@gmail.com>

include $(INCLUDE_DIR)/package.mk

define Package/ucode-mod-snmp-client
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Pure ucode SNMPv1/v2c client library
  DEPENDS:=+ucode +ucode-mod-socket
  PKGARCH:=all
endef

define Package/ucode-mod-snmp-client/description
  A lightweight, zero-C-dependency SNMPv1 and SNMPv2c client library written
  in pure ucode. Provides ASN.1/BER packet encoding/decoding and UDP session
  helpers for GET and GETNEXT subtree walks.
endef

define Build/Compile
	true
endef

define Package/ucode-mod-snmp-client/install
	$(INSTALL_DIR) $(1)/usr/share/ucode/snmp-client
	$(INSTALL_DATA) ./files/snmp-client.uc $(1)/usr/share/ucode/snmp-client.uc
	$(INSTALL_DATA) ./files/snmp-client/ber.uc $(1)/usr/share/ucode/snmp-client/ber.uc
	$(INSTALL_DATA) ./files/snmp-client/session.uc $(1)/usr/share/ucode/snmp-client/session.uc
endef

$(eval $(call BuildPackage,ucode-mod-snmp-client))
