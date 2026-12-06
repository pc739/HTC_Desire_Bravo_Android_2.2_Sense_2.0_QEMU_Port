@echo off
set ANDROID_AVD_HOME=F:\AndroidEmu\avd
set ANDROID_SDK_ROOT=F:\AndroidEmu
set DIR=F:\AndroidEmu\images\HTC Desire 2.2 Sense\images
cd /d F:\AndroidEmu\tools
emulator-arm.exe -avd HTC_Desire_22_Sense -sysdir "%DIR%" -kernel "%DIR%\kernel_armv7" -ramdisk "%DIR%\ramdisk.img" -system "%DIR%\system_anim_v8.img" -initdata "%DIR%\userdata.img" -partition-size 512 -memory 512 -port 5554 -skin 480x800 -gpu off -show-kernel -logcat "*:V" -qemu -cpu cortex-a8
pause
