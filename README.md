# ZWRT IPQ807x NSS

Xiaomi/小米 AX3600 的 OpenWrt 固件，Qualcomm NSS 硬件加速。

简体中文 · [English](README.en.md)

[![downloads](https://img.shields.io/github/downloads/jerome3389-a11y/ipq807x-nss/total)](https://github.com/jerome3389-a11y/ipq807x-nss/releases) [![release](https://img.shields.io/github/v/release/jerome3389-a11y/ipq807x-nss)](https://github.com/jerome3389-a11y/ipq807x-nss/releases) [![build](https://github.com/jerome3389-a11y/ipq807x-nss/actions/workflows/build-ipq807x.yml/badge.svg)](https://github.com/jerome3389-a11y/ipq807x-nss/actions/workflows/build-ipq807x.yml)

> 状态：项目搭建中，未真机验证。
>
> 上游：[AgustinLorenzo/openwrt](https://github.com/AgustinLorenzo/openwrt)
>
> SQM 为软件版 sqm-scripts：本底包/feed 无 sqm-scripts-nss。

## 支持的板本

| 板本 | 设备 | 状态 |
|---|---|---|
| AX3600 | Xiaomi/小米 AX3600（5G 160 MHz） | 未真机验证 |
| 其他型号 | — | 不支持，刷错变砖 |

## 刷机

保留原厂 U-Boot。首次安装：降级官方固件 1.0.17 开 SSH，ubiformat 刷 initramfs，再 sysupgrade 刷正式固件。升级用 LuCI 刷机页的固件更新（一键下载刷入，保留配置）。救砖用原厂 U-Boot 的 TFTP。

## 出厂默认凭证

| 项目 | 默认值 |
|---|---|
| WiFi SSID | ZWRT / ZWRT_5G |
| WiFi 密码 | 12345678（WPA2） |
| Root 密码 | password |

公开默认值，刷机后请立即修改。

## 编译

底包 AgustinLorenzo/openwrt `main_nss_wifi_julius`（pinned），内核 7.3，NSS 固件 12.5。单分支 `main`，构建时以 `channel` 输入选正式版（stable）或测试版（beta）；手动触发为正式版，上游变动时自动构建测试版（每周一检查）。

| 输入 | 可选值 | 默认 |
|---|---|---|
| `channel` | `stable` / `beta` | `stable` |
| `firmware` | `12.5` / `11.4` | `12.5` |

## 注意事项

- NSS 固件是专有二进制 blob；caldata 来自设备自己的 ART 分区

## 已知问题

上游产生、本项目不做修改的问题。严重程度：无 = 仅日志噪音；低 = 功能受限但有说明。

| 已知问题 | 严重程度 | 影响范围 |
|---|---|---|
| 老设备 WiFi 断连 `excessive missing ACKs`，新设备正常。已试无效：关组播转单播、关 802.11k/v、换信道、上行 OFDMA/MU-MIMO 禁用补丁、TQM 固件丢帧补丁（均 IPQ6018 实测无效已撤）；已排除干扰、弱信号；`disassoc_low_ack 0` 只改日志不治断。疑 ath11k 驱动/闭源射频固件兼容，无法解决 | 低 | 老设备 WiFi |
| `block: unable to load configuration (fstab: Entry not found)` | 无 | 日志 |
| `hostapd: rmdir[ctrl_interface=/var/run/hostapd]: Permission denied`，netifd 建目录、hostapd 降权后删不掉 | 无 | 日志；WiFi 不受影响 |
| `procd: Got unexpected signal 1`，SIGHUP 重载信号 | 无 | 日志 |
| `gpio_button_hotplug: loading out-of-tree module taints kernel`、`nat46: module loaded`、`qca-ssdk ... INFO`，模块加载信息 | 无 | 日志 |
| `ath11k: htt event 48 not handled`，驱动未处理的事件通知 | 无 | 日志 |
| `overlayfs: null uuid detected`、`check access for rdinit=/init failed`，squashfs/initramfs 启动常规 | 无 | 日志 |
| NSS 固件 12.5 不支持 Mesh/WDS 硬件加速（只有 11.4 支持） | 低 | Mesh/WDS 走软件转发 |
| 无 USB 口：无存储/aria2/打印共享 | 低 | 插件集 |
| 保留原厂 U-Boot，首次安装需降级 1.0.17 开 SSH 后 ubiformat initramfs | 低 | 安装流程 |
