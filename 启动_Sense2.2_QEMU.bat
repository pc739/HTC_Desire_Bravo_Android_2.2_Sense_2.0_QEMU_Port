@echo off
chcp 65001 >nul
set DIR=F:\AndroidEmu\images\HTC Desire 2.2 Sense\images
set ANDROID_AVD_HOME=F:\AndroidEmu\avd
cd /d F:\AndroidEmu\tools
emulator-arm.exe -avd HTC_Desire_22 -sysdir "%DIR%" -kernel "%DIR%\kernel_armv7" -ramdisk "%DIR%\ramdisk.img" -system "%DIR%\system.img" -initdata "%DIR%\userdata.img" -partition-size 512 -memory 512 -port 5554 -no-boot-anim -gpu off -show-kernel -qemu -cpu cortex-a8
pause
