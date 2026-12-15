# 加设备：Xiaomi/小米 AX3600 及其他 IPQ807x 设备

本仓库目前只有 AX3600 一个配置。加新设备时按下面顺序做，不要
跳步，尤其不要把 AX3600 的镜像改个名就当成别板子的固件发出去。

> 前提：本仓库只放脚本和配置，设备 profile/DTS 在底包
> （AgustinLorenzo/openwrt，分支 `main_nss_wifi_julius`，PPE-NSS）
> 里。加设备 = 先在底包侧把 profile 做出来（或确认底包里已经
> 有），再回本仓库加配置和矩阵。

## 第 0 步：先把硬件定义清楚（不做这步，后面全是猜）

IPQ807x 家族 SoC 档位、射频、内存、闪存各不相同。动手之前，
对每一台样机记录：

1. 型号与 profile 名：AX3600 的 profile 以底包里实际的为准，
   不要凭型号猜。
2. SoC 档位：AX3600 是 IPQ8071A。档位不同，固件不通用。
3. 射频：AX3600 无 USB 口，WiFi 为 802.11ax HE160。选错镜像
   的直接后果就是 WiFi 异常。
4. 内存：AX3600 是 512 MB。不要照搬 CR880X 的 256 MB 档位。
5. 闪存：NAND/UBI，首次安装用 initramfs-factory.ubi，之后
   sysupgrade。不要套 JDCloud 的 eMMC 流程。
6. ART/caldata：从设备自己的 ART 分区 dump 一份存档。
   **不要把别的板子的 caldata 拷进新板子的镜像。**
7. 原厂固件版本和闪存布局：**必须实测，不能直接套 AX3600 的。**
   AX3600 保留原厂 U-Boot（降级 1.0.17 开 SSH，ubiformat 写
   initramfs，TFTP 恢复）；新设备先确认自己的恢复路径。

## 第 1 步：确认底包侧有 profile

在底包（AgustinLorenzo/openwrt，分支 `main_nss_wifi_julius`）
里确认目标设备的 profile 和 DTS 已经存在：

1. DTS 里有该设备的节点，且包含 NSS/PPE 相关节点；节点缺失时
   硬件转发静默失败——能开机、能 ping，只是没有流量走硬件。
2. LED、按键、闪存分区按实测写进 DTS，不要从 AX3600 复制后
   不验证。

如果底包侧没有该 profile，先在底包侧做出来（fork 底包或给
底包提 PR），再回本仓库。

## 第 2 步：回本仓库加配置

1. 复制 `configs/xiaomi_ax3600.config` 为新文件，只改设备符号
   那一行（符号名以底包里实际的 profile 名为准）。
2. 按设备特性调整包：无 USB 口的板子不选 USB 存储/aria2 一套；
   每个包加之前先算内存账。

## 第 3 步：往 workflow 矩阵里加一行

两处要改（都在 `.github/workflows/build-ipq807x.yml` 里）：

1. `workflow_dispatch` 的 `device` 选项里加新 profile 名。
2. `strategy.matrix.device` 列表里加新 profile 名。
3. “Apply device config”那一步的 `case` 里加一行映射。

## 第 4 步：真机冒烟测试（每块板子、每次首发都跑）

先按该板子实测的首次安装方式走一遍，不要照搬 AX3600 的步骤。
启动后依次确认：

```sh
logread -e nss
# 应该看到 NSS/PPE 启动日志
# LuCI 能打开，语言跟随浏览器，简体中文可用
# WiFi 两个频段都能起来，5G 按需确认 160 MHz
# 满速流量下 top 的 idle 应该保持在高位
```

> 注意：AX3600 本身尚未真机验证；首次真机时先确认 NSS/PPE
> 的 debugfs 路径和加速计数，再按上面核对，不要套 CR880X /
> JDCloud 的 ECM 检查项（PPE 路由上 ECM 状态页是死代码）。
