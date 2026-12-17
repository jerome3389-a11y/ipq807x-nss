# ZWRT IPQ807x NSS

Xiaomi/小米 AX3600 的 OpenWrt 固件，Qualcomm NSS 硬件加速。

简体中文 · [English](README.en.md)

介绍、特性、下载：[zwrt.us.ci](https://zwrt.us.ci) [![downloads](https://img.shields.io/github/downloads/jerome3389-a11y/ipq807x-nss/total)](https://github.com/jerome3389-a11y/ipq807x-nss/releases) [![release](https://img.shields.io/github/v/release/jerome3389-a11y/ipq807x-nss)](https://github.com/jerome3389-a11y/ipq807x-nss/releases) [![build](https://github.com/jerome3389-a11y/ipq807x-nss/actions/workflows/build-ipq807x.yml/badge.svg)](https://github.com/jerome3389-a11y/ipq807x-nss/actions/workflows/build-ipq807x.yml)

> 状态：项目搭建中，未真机验证。
>
> 上游：[AgustinLorenzo/openwrt](https://github.com/AgustinLorenzo/openwrt)

## 支持的板本

| 板本 | 设备 | 状态 |
|---|---|---|
| AX3600 | Xiaomi/小米 AX3600（5G 160 MHz） | 未真机验证 |
| 其他型号 | — | 不支持，刷错变砖 |

## 刷机

保留原厂 U-Boot。首次安装：降级官方固件 1.0.17 开 SSH，ubiformat 刷 initramfs，再 sysupgrade 刷正式固件。升级用 `sysupgrade.bin`，LuCI 里刷。救砖用原厂 U-Boot 的 TFTP。

## 出厂默认凭证

| 项目 | 默认值 |
|---|---|
| WiFi SSID | ZWRT / ZWRT_5G |
| WiFi 密码 | 12345678（WPA2） |
| Root 密码 | password |

公开默认值，刷机后请立即修改。

## 编译

底包 AgustinLorenzo/openwrt `main_nss_wifi_julius`（pinned），内核 7.3，NSS 固件 12.5。手动触发或上游变动自动构建测试版（每周一检查）；`main` 出正式版，`test` 出测试版。

| 输入 | 可选值 | 默认 |
|---|---|---|
| `firmware` | `12.5` / `11.4` | `12.5` |

## 注意事项

- NSS 固件是专有二进制 blob；caldata 来自设备自己的 ART 分区

## 已知问题

上游产生、本项目不做修改的问题。严重程度：无 = 仅日志噪音；低 = 功能受限但有说明。

| 已知问题 | 严重程度 | 影响范围 |
|---|---|---|
| `hostapd: rmdir[ctrl_interface=/var/run/hostapd]: Permission denied`，netifd 建目录、hostapd 降权后删不掉 | 无 | 日志；WiFi 不受影响 |
| `procd: Got unexpected signal 1`，SIGHUP 重载信号 | 无 | 日志 |
| USB phy `supply ... not found, using dummy regulator`，上游 DTS 不声明供电 | 无 | 日志；USB 正常 |
| `gpio_button_hotplug: loading out-of-tree module taints kernel`、`nat46: module loaded`、`qca-ssdk ... INFO`，模块加载信息 | 无 | 日志 |
| `ath11k: htt event 48 not handled`，驱动未处理的事件通知 | 无 | 日志 |
| `overlayfs: null uuid detected`、`check access for rdinit=/init failed`，squashfs/initramfs 启动常规 | 无 | 日志 |
| `odhcpd: no public prefix on lan ... ra_lifetime to 0`，运营商未下发 IPv6 前缀（CGNAT）时的正确行为 | 低 | LAN 无公网 IPv6 前缀时无默认路由通告 |
| NSS 固件 12.5 不支持 Mesh/WDS 硬件加速（只有 11.4 支持） | 低 | Mesh/WDS 走软件转发 |
| 内核 flow offloading 必须关，否则 NSS 加速失效 | 低 | 配置约束 |
| NSS 固件是专有二进制 blob，caldata 来自设备自己的 ART 分区，ART/SBL1 不可刷写 | 低 | 刷机约束 |
| 首次安装必须先刷 U-Boot 再刷 factory 镜像，原厂 web 刷不了第三方固件 | 低 | 安装流程 |
| USB 存储不支持 btrfs（ext4/vfat/exfat 正常） | 低 | USB 存储 |
| 未经真机验证 | 中 | 全部功能 |
| 无 USB 口：无存储/aria2/打印共享 | 低 | 插件集 |
| 保留原厂 U-Boot，首次安装需降级 1.0.17 开 SSH 后 ubiformat initramfs | 低 | 安装流程 |
