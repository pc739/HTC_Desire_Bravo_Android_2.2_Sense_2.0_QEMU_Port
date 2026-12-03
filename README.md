# HTC Desire (Bravo) · Android 2.2 + Sense 2.0 → QEMU(goldfish)

**仓库名即系统真实版本：HTC Desire (Bravo)，Android 2.2，Sense 2.0**

**当前版本：v1.0.0（2026-12-03）** — 下载：<https://github.com/pc739/HTC_Desire_Bravo_Android_2.2_Sense_2.0_QEMU_Port/releases/tag/v1.0.0>

| 项 | 值 |
|---|---|
| 机型 | HTC Desire（代号 Bravo） |
| Android | 2.2（API 8，Froyo） |
| HTC 定制 | Sense 2.0 |
| 原厂包 | RUU_Bravo_Froyo_HTC_WWE_2.29.405.5 |
| 引擎 | Android Emulator 旧版 goldfish（emulator-arm / emulator64-arm） |
| 状态 | v1.0.0 已实测进系统 |

已实测：内核完整启动、yaffs2 正确挂载 /system、zygote 稳定、system_server 运行、HTC Launcher / vending / WDMReceiver 收到 boot completed，SurfaceFlinger 正常出帧（时钟走动、状态栏刷新）。

## 产物与校验（v1.0.0，Release 附件可直接下）

| 文件 | 大小 | MD5 |
|---|---|---|
| system.img（part0~part3 合并） | 258,198,336 B | 580e4b39e57477b80172e09d4eb76d25 |
| ramdisk.img（原厂 HTC ramdisk，必须用） | 167,324 B | d2ad5f61951d9ec7388197581d3ec067 |
| kernel_armv7（自建 ARMv7 goldfish 内核） | 1,608,880 B | a729726b488c71cedfce5c327503ac34 |
| Start_Sense2.2_QEMU.bat | 422 B | — |

合并：

```
copy /b system.img.part0+system.img.part1+system.img.part2+system.img.part3 system.img
```

## 启动（v1.0.0）

必须带 `-gpu off` 与 `-qemu -cpu cortex-a8`：

```
emulator-arm.exe -avd HTC_Desire_22 -sysdir "%DIR%" -kernel "%DIR%\kernel_armv7" -ramdisk "%DIR%\ramdisk.img" -system "%DIR%\system.img" -initdata "%DIR%\userdata.img" -partition-size 512 -memory 512 -port 5554 -no-boot-anim -gpu off -show-kernel -qemu -cpu cortex-a8
```

## 版本变更记录

- **v1.0.0（2026-12-03）**：Bravo 首次完整进系统。修正 dalvik odex deps 校验（换回原厂 ramdisk 的 9 项 BOOTCLASSPATH）、切自建 ARMv7 goldfish 内核 + `-cpu cortex-a8`、yaffs2 带 tags ECC 重打包。
- **v0.1.0-dev**：两份 RUU 取包（HTC 256 字节签名头偏移绕过）、yaffs2 解包与图形栈改造（egl.cfg 走软渲染、删 adreno200 库）。

## 技术要点

1. RUU 的 rom.zip 前面只有 256 字节 HTC 签名头，`tail -c +257` 后即标准可读 zip。
2. yaffs2 重打包必须带 tags ECC，否则内核报 `yaffs bug: yaffs_guts.c 6666`，/system 为空。用 AOSP yaffs2 utils 以 `-DCONFIG_YAFFS_DOES_ECC` 编出 mkyaffs2image_ecc。
3. dalvik odex 校验：每项依赖的签名 = 被依赖 odex 内嵌 dex 头里的 20 字节 `signature`；依赖条目数必须与 BOOTCLASSPATH 条目数完全相同。用 AVD 自带 ramdisk（5 项）必然 `odex has stale dependencies`，换回原厂 ramdisk（9 项 HTC 专用）即通过。
4. 引擎自带 2.2 内核为 ARM926(v5TE)，而 HTC 二进制多为 ARMv7 Thumb-2，一取指即崩；改用自建 `MACH_GOLDFISH_ARMV7` 内核并显式 `-cpu cortex-a8`。

## 同系列

- HTC Hero（Android 1.5 + 初代 Sense）移植尚未完成，后续单独建仓。
