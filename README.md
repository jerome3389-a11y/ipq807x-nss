# ZWRT IPQ807x NSS

Xiaomi AX3600 的 OpenWrt 固件，Qualcomm NSS 硬件加速。

简体中文 · [English](README.en.md)

介绍、特性、下载：[zwrt.us.ci](https://zwrt.us.ci) · [Releases 下载](https://github.com/jerome3389-a11y/ipq807x-nss/releases)

> 状态：项目搭建中，只构建验证，未真机验证。
>
> 上游：[AgustinLorenzo/openwrt](https://github.com/AgustinLorenzo/openwrt)

## 支持的板本

| 板本 | 设备 | 状态 |
|---|---|---|
| AX3600 | Xiaomi AX3600（5G 160 MHz） | 未真机验证 |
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

底包 AgustinLorenzo/openwrt `main_nss_wifi_julius`（pinned），内核 6.18，NSS 固件 12.5。手动触发或上游变动自动构建测试版（每周一检查）；`main` 出正式版，`test` 出测试版。

| 输入 | 可选值 | 默认 |
|---|---|---|
| `firmware` | `12.5` / `11.4` | `12.5` |

## 注意事项

- 内核 flow offloading 必须关，否则 NSS 加速失效
- NSS 固件 12.5 不支持 Mesh 硬件加速（只有 11.4 支持）
- NSS 固件是专有二进制 blob；caldata 来自设备自己的 ART 分区
