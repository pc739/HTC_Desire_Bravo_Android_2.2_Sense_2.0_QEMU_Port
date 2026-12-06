# HTC Desire (Bravo) · Android 2.2 + Sense 2.0 → QEMU(goldfish)

**仓库名即系统真实版本：HTC Desire (Bravo)，Android 2.2，Sense 2.0**

**当前版本：v3.0（2026-12-06）** — 开机动画（含闪烁段）与开机音进入系统分区

| 项 | 值 |
|---|---|
| 机型 | HTC Desire（代号 Bravo） |
| Android | 2.2（API 8，Froyo） |
| HTC 定制 | Sense 2.0 |
| 原厂包 | RUU_Bravo_Froyo_HTC_WWE_2.29.405.5 |
| 引擎 | Android Emulator 旧版 goldfish（emulator-arm） |
| 状态 | v3.0 已实测：动画两个 part 顺序播完（白底 htc + quietly brilliant，含末尾呼吸闪烁），进 Sense 桌面 |

## v3.0 主要变更

1. **开机动画不亮的真正根因**：`/system/build.prop` 里的 `debug.sf.nobootanimation=1`。改成 `0` 后日志立刻出现 `HtcBootAnimation: play animation 0!` / `play animation 1!`，屏幕出白底 htc 绿标；之前所有「no zip / 找不到包」的判断都是误判——包没坏，是被这个开关关掉了。
2. **动画包结构**：`480 800 15`，`p 1 0 part1` + `p 0 0 part2`。part1 60 帧（写 `quietly brilliant` 的逐字动画），part2 98 帧（24 帧静止 + 74 帧末尾呼吸闪烁）。总计 158 帧，`zip -0` 全不压缩。
3. **闪烁段来源**：原厂包里 part2 只有静止帧，末尾那段反复呼吸闪烁的帧是从已合成的 60fps 预览视频里逐帧提取（第 85–158 帧）补回去的。
4. **开机音**：`android_audio.mp3`（65,200 B，原厂）同时放入 `/system/media/` 与 `/system/etc/customer/`。播放器二进制里确认支持 desc 的 `audio` / `audiostart` / `useAudio` 三个键，并会打 `Audio Path: %s`、`play mp3 now!`。
5. **音频实测结论（重要）**：模拟器控制台里 `Audio Path` / `play mp3 now!` 都未出现，动画照常播。原因是播放器起播前要查 `settings.db` 的 `mode_ringer` / `volume_ring`，且开机阶段音频服务尚未起来；老金鱼 goldfish 音频通路在 `-gpu off` 软件渲染下也不通。⇒ **开机音在这套模拟器上出不来是环境限制，不是包的问题**。需要听音只能听合成视频（见下方链接）。
6. 曾尝试 60fps 补帧版（625 帧）：播放器解不动，动画整体变慢，已回退到 15fps。

## 产物与校验（v3.0）

| 文件 | 大小 | MD5 |
|---|---|---|
| system_anim_v8.img | 260,219,520 B | 06b8d82625861dbc7101cddf826e59ed |
| Desire_bootanimation_v3.0.zip | 2,528,249 B | aae49eff855c0b222edff8e6e12fdf34 |
| android_audio.mp3（原厂开机音） | 65,200 B | — |

system_anim_v8.img SHA256：`76784ff4a4748862c881964b741c23792e5ecad7464d644939619ecc3170964e`

下载（CDN 直链）：

- 镜像：<https://aka.doubaocdn.com/s/fjEpMnFOp5>
- 动画包：<https://aka.doubaocdn.com/s/k2uJnGpYuQ>
- 开机音：<https://aka.doubaocdn.com/s/sVV8q71yVw>
- 动画+音轨合成视频：<https://aka.doubaocdn.com/s/MBVMCEti6J>

> 260MB 的镜像无法通过文本接口推到仓库，Release 附件需手动挂载；CDN 链接仅作临时下载。

## 启动（v3.0，带动画）

必须带 `-gpu off` 与 `-qemu -cpu cortex-a8`，且**不能带 `-no-boot-anim`**，否则动画被引擎直接跳过：

```
emulator-arm.exe -avd HTC_Desire_22 -sysdir "%DIR%" -kernel "%DIR%\kernel_armv7" -ramdisk "%DIR%\ramdisk.img" -system "%DIR%\system_anim_v8.img" -initdata "%DIR%\userdata.img" -partition-size 512 -memory 512 -port 5554 -skin 480x800 -gpu off -show-kernel -logcat "*:V" -qemu -cpu cortex-a8
```

注意：动画日志在控制台里可能出现「只打了内存 1GB、其余什么都没有」，那是 PowerShell 重定向吞了 stdout；用 CMD 或双击 bat 才有实时输出。

## 版本变更记录

- **v3.0（2026-12-06）**：修好 `debug.sf.nobootanimation`，动画两个 part 正常播放；补齐 part2 末尾 74 帧呼吸闪烁；开机音写入 media / etc-customer 两处；确认模拟器音频通路阻塞（声音只能靠合成视频验证）。
- **v2.0（2026-12-04）**：修复锁屏整层黑屏（禁锁屏应用），移除必然崩的 Mode10 动态壁纸。
- **v1.0.0（2026-12-03）**：Bravo 首次完整进系统。dalvik odex deps 校验修正、自建 ARMv7 goldfish 内核 + `-cpu cortex-a8`、yaffs2 带 tags ECC 重打包。
- **v0.1.0-dev**：两份 RUU 取包（256 字节签名头偏移绕过）、yaffs2 解包与图形栈改造。

## 技术要点

1. RUU 的 rom.zip 前面只有 256 字节 HTC 签名头，`tail -c +257` 后即标准可读 zip。
2. yaffs2 重打包必须带 tags ECC，否则内核报 `yaffs bug: yaffs_guts.c 6666`，/system 为空。
3. dalvik odex 校验：依赖签名取被依赖 odex 内嵌 dex 头的 20 字节 `signature`，条目数须与 BOOTCLASSPATH 完全一致；必须用原厂 9 项 ramdisk。
4. 引擎自带 2.2 内核为 ARM926(v5TE)，HTC 二进制是 ARMv7 Thumb-2，一取指即崩；改自建 `MACH_GOLDFISH_ARMV7` 内核并显式 `-cpu cortex-a8`。
5. 截屏判读：模拟器窗口没有前台焦点时 `CopyFromScreen` 抓到的是纯白/纯黑假象，必须先 `SetForegroundWindow` + 点击激活再截；多轮「白屏」结论很可能是这个假象。
6. HTC 播放器支持的 desc 键：`width` / `height` / `framerate` / `part1~3` / `audio` / `audiostart` / `useAudio`，并支持 `%d %d %d` 与 `p %d %d %s` 两种行格式。

## 同系列

- HTC Hero（Android 1.5 + 初代 Sense）移植到老金鱼，已可进 Rosie 桌面，单独建仓。
