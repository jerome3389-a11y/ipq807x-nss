# ZWRT IPQ807x NSS

OpenWrt firmware for the Xiaomi/小米 AX3600 with Qualcomm NSS hardware acceleration.

[简体中文](README.md) · English

Overview, features, download: [zwrt.us.ci](https://zwrt.us.ci) [![downloads](https://img.shields.io/github/downloads/jerome3389-a11y/ipq807x-nss/total)](https://github.com/jerome3389-a11y/ipq807x-nss/releases) [![release](https://img.shields.io/github/v/release/jerome3389-a11y/ipq807x-nss)](https://github.com/jerome3389-a11y/ipq807x-nss/releases) [![build](https://github.com/jerome3389-a11y/ipq807x-nss/actions/workflows/build-ipq807x.yml/badge.svg)](https://github.com/jerome3389-a11y/ipq807x-nss/actions/workflows/build-ipq807x.yml)

> Status: project scaffold, not yet verified on hardware.
>
> Upstream: [AgustinLorenzo/openwrt](https://github.com/AgustinLorenzo/openwrt)

## Supported boards

| Board | Device | Status |
|---|---|---|
| AX3600 | Xiaomi/小米 AX3600 (5 GHz 160 MHz) | Not yet verified |
| Other models | — | Not supported — wrong flash bricks it |

## Flashing

Stock U-Boot is kept. First install: downgrade stock firmware to 1.0.17 for SSH, ubiformat the initramfs image, then sysupgrade to the release firmware. Upgrades use `sysupgrade.bin` in LuCI. Recovery is the stock U-Boot TFTP.

## Default credentials

| Item | Default |
|---|---|
| Wi-Fi SSID | ZWRT / ZWRT_5G |
| Wi-Fi password | 12345678 (WPA2) |
| Root password | password |

Public defaults — change them right after flashing.

## Building

Base AgustinLorenzo/openwrt `main_nss_wifi_julius` (pinned), kernel 7.3, NSS firmware 12.5. Manual dispatch, or automatic beta builds when upstream moves (checked Mondays); `main` publishes stable, `test` publishes beta.

| Input | Options | Default |
|---|---|---|
| `firmware` | `12.5` / `11.4` | `12.5` |

## Notes

- NSS firmware is a proprietary binary blob; caldata comes from the device's own ART partition

## Known issues

Produced upstream and not patched by this project. Severity: none = log noise only; low = limited function, documented.

| Known issue | Severity | Scope |
|---|---|---|
| `hostapd: rmdir[ctrl_interface=/var/run/hostapd]: Permission denied`: netifd creates the directory, unprivileged hostapd cannot remove it | none | log only; WiFi unaffected |
| `procd: Got unexpected signal 1`: SIGHUP reload | none | log only |
| USB phy `supply ... not found, using dummy regulator`: upstream DTS declares no supplies | none | log only; USB works |
| `gpio_button_hotplug: loading out-of-tree module taints kernel`, `nat46: module loaded`, `qca-ssdk ... INFO`: module load notices | none | log only |
| `ath11k: htt event 48 not handled`: unhandled driver event notice | none | log only |
| `overlayfs: null uuid detected`, `check access for rdinit=/init failed`: normal squashfs/initramfs boot | none | log only |
| `odhcpd: no public prefix on lan ... ra_lifetime to 0`: correct behavior when the carrier delegates no IPv6 prefix (CGNAT) | low | no default-route advertisement without a public IPv6 prefix on LAN |
| NSS firmware 12.5 has no Mesh/WDS hardware offload (only 11.4 does) | low | Mesh/WDS uses software forwarding |
| Kernel flow offloading must stay off or NSS acceleration breaks | low | configuration constraint |
| First install requires U-Boot first, then the factory image; stock web UI cannot flash third-party firmware | low | install flow |
| USB storage has no btrfs support (ext4/vfat/exfat work) | low | USB storage |
| Not device-verified | medium | all function |
| No USB port: no storage/aria2/printer sharing | low | plugin set |
| Stock U-Boot kept; first install needs downgrade to 1.0.17 for SSH, then ubiformat initramfs | low | install flow |
