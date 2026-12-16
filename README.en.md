# ZWRT IPQ807x NSS

OpenWrt firmware for the Xiaomi/小米 AX3600 with Qualcomm NSS hardware acceleration.

[简体中文](README.md) · English

Overview, features, download: [zwrt.us.ci](https://zwrt.us.ci) · [Releases](https://github.com/jerome3389-a11y/ipq807x-nss/releases)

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

## Known log messages (harmless, from upstream)

These come from the upstream kernel, drivers, or services and do not affect function; this project does not patch them out:

- `hostapd: rmdir[ctrl_interface=/var/run/hostapd]: Permission denied`: netifd creates the directory, unprivileged hostapd cannot remove it; WiFi is unaffected
- `procd: Got unexpected signal 1`: SIGHUP reload, normal mechanism
- USB phy `supply ... not found, using dummy regulator`: upstream DTS declares no supplies; USB works via dummy regulators
- `gpio_button_hotplug: loading out-of-tree module taints kernel`, `nat46: module loaded`, `qca-ssdk ... INFO`: module load notices
- `ath11k: htt event 48 not handled`: unhandled driver event notice
- `overlayfs: null uuid detected`, `check access for rdinit=/init failed`: normal squashfs/initramfs boot
- `odhcpd: no public prefix on lan ... ra_lifetime to 0`: correct behavior when the carrier delegates no IPv6 prefix (CGNAT)
