# ZWRT IPQ807x NSS

OpenWrt firmware for the Xiaomi AX3600 with Qualcomm NSS hardware acceleration.

[简体中文](README.md) · English

Overview, features, download: [zwrt.us.ci](https://zwrt.us.ci) · [Releases](https://github.com/jerome3389-a11y/ipq807x-nss/releases)

> Status: project scaffold, build-verified only, not yet verified on hardware.
>
> Upstream: [AgustinLorenzo/openwrt](https://github.com/AgustinLorenzo/openwrt)

## Supported boards

| Board | Device | Status |
|---|---|---|
| AX3600 | Xiaomi AX3600 (5 GHz 160 MHz) | Not yet verified |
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

Base AgustinLorenzo/openwrt `main_nss_wifi_julius` (pinned), kernel 6.18, NSS firmware 12.5. Manual dispatch, or automatic beta builds when upstream moves (checked Mondays); `main` publishes stable, `test` publishes beta.

| Input | Options | Default |
|---|---|---|
| `firmware` | `12.5` / `11.4` | `12.5` |

## Notes

- Kernel flow offloading must stay off, or NSS acceleration stops working
- NSS firmware 12.5 has no Mesh hardware acceleration (only 11.4 does)
- NSS firmware is a proprietary binary blob; caldata comes from the device's own ART partition
