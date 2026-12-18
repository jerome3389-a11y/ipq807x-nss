# ZWRT IPQ807x NSS

OpenWrt firmware for the Xiaomi/小米 AX3600 with Qualcomm NSS hardware acceleration.

[简体中文](README.md) · English

[![downloads](https://img.shields.io/github/downloads/jerome3389-a11y/ipq807x-nss/total)](https://github.com/jerome3389-a11y/ipq807x-nss/releases) [![release](https://img.shields.io/github/v/release/jerome3389-a11y/ipq807x-nss)](https://github.com/jerome3389-a11y/ipq807x-nss/releases) [![build](https://github.com/jerome3389-a11y/ipq807x-nss/actions/workflows/build-ipq807x.yml/badge.svg)](https://github.com/jerome3389-a11y/ipq807x-nss/actions/workflows/build-ipq807x.yml)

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
| Online update check works, online upgrade XHR timeout (background-script fix pushed, not device-verified) | medium | online upgrade |
| Old devices WiFi disconnect `excessive missing ACKs`, new devices fine; multicast-to-unicast, 802.11k/v, channel, interference excluded; suspected ath11k closed firmware compatibility, unfixable | low | old device WiFi |
| `block: unable to load configuration (fstab: Entry not found)` | 无 | 日志 |
| Online update check works, online upgrade XHR timeout (background-script fix pushed, not device-verified) | medium | online upgrade |
| Old devices WiFi disconnect `excessive missing ACKs`, new devices fine; multicast-to-unicast, 802.11k/v, channel, interference excluded; suspected ath11k closed firmware compatibility, unfixable | low | old device WiFi |
| `block: unable to load configuration (fstab: Entry not found)` | none | log |
| `hostapd: rmdir[ctrl_interface=/var/run/hostapd]: Permission denied`: netifd creates the directory, unprivileged hostapd cannot remove it | none | log only; WiFi unaffected |
| `procd: Got unexpected signal 1`: SIGHUP reload | none | log only |
| `gpio_button_hotplug: loading out-of-tree module taints kernel`, `nat46: module loaded`, `qca-ssdk ... INFO`: module load notices | none | log only |
| `ath11k: htt event 48 not handled`: unhandled driver event notice | none | log only |
| `overlayfs: null uuid detected`, `check access for rdinit=/init failed`: normal squashfs/initramfs boot | none | log only |
| NSS firmware 12.5 has no Mesh/WDS hardware offload (only 11.4 does) | low | Mesh/WDS uses software forwarding |
| First install requires U-Boot first, then the factory image; stock web UI cannot flash third-party firmware | low | install flow |
| No USB port: no storage/aria2/printer sharing | low | plugin set |
| Stock U-Boot kept; first install needs downgrade to 1.0.17 for SSH, then ubiformat initramfs | low | install flow |
