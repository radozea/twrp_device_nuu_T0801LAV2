#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 SebaUbuntu's TWRP device tree generator
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/nuu/T0801LAV2

# For building with minimal manifest
ALLOW_MISSING_DEPENDENCIES := true

# Architecture
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_USES_64_BIT_BINDER := true

# APEX
OVERRIDE_TARGET_FLATTEN_APEX := true

# Bootloader
TARGET_BOOTLOADER_BOARD_NAME := tb8765ap1_bsp_1g_k419
TARGET_NO_BOOTLOADER := true

# Display
TARGET_SCREEN_DENSITY := 240

# Kernel
BOARD_BOOTIMG_HEADER_VERSION := 2
BOARD_KERNEL_BASE := 0x40000000
BOARD_KERNEL_CMDLINE := bootopt=64S3,32S1,32S1 buildvariant=user
BOARD_KERNEL_PAGESIZE := 2048
BOARD_RAMDISK_OFFSET := 0x05000000
BOARD_KERNEL_TAGS_OFFSET := 0x04000000
BOARD_MKBOOTIMG_ARGS += --header_version $(BOARD_BOOTIMG_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS += --ramdisk_offset $(BOARD_RAMDISK_OFFSET)
BOARD_MKBOOTIMG_ARGS += --tags_offset $(BOARD_KERNEL_TAGS_OFFSET)
BOARD_KERNEL_IMAGE_NAME := Image.gz
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_KERNEL_SEPARATED_DTBO := true
TARGET_KERNEL_CONFIG := T0801LAV2_defconfig
TARGET_KERNEL_SOURCE := kernel/nuu/T0801LAV2

# Kernel - prebuilt
TARGET_FORCE_PREBUILT_KERNEL := true
ifeq ($(TARGET_FORCE_PREBUILT_KERNEL),true)
TARGET_PREBUILT_KERNEL := $(DEVICE_PATH)/prebuilt/Image.gz
# Let AOSP generate $(PRODUCT_OUT)/dtb.img from prebuilt/dtb/*.dtb (it cats
# them), which it then passes to mkbootimg as --dtb automatically. Pointing
# --dtb straight at a source path leaves ninja with no rule for dtb.img.
# Keep INCLUDE_DTB_IN_BOOTIMG enabled: this device's stock boot image carries
# the dt_table blob in the header-v2 dtb field.
BOARD_INCLUDE_DTB_IN_BOOTIMG := true
BOARD_PREBUILT_DTBIMAGE_DIR := $(DEVICE_PATH)/prebuilt/dtb
endif

# Partitions
BOARD_FLASH_BLOCK_SIZE := 131072 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_BOOTIMAGE_PARTITION_SIZE := 25165824
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 25165824
BOARD_HAS_LARGE_FILESYSTEM := true
BOARD_SYSTEMIMAGE_PARTITION_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_VENDOR := vendor
BOARD_SUPER_PARTITION_SIZE := 9126805504 # TODO: Fix hardcoded value
BOARD_SUPER_PARTITION_GROUPS := nuu_dynamic_partitions
BOARD_NUU_DYNAMIC_PARTITIONS_PARTITION_LIST := system vendor product
BOARD_NUU_DYNAMIC_PARTITIONS_SIZE := 9122611200 # TODO: Fix hardcoded value

# Platform
TARGET_BOARD_PLATFORM := mt6739

# Recovery
# NOTE: must be UNSET, not 'false' - build/make/core/Makefile tests this
# with ifdef, which is true for ANY non-empty value, so 'false' enables it
# and demands a recovery dtbo we do not have.
BOARD_INCLUDE_RECOVERY_DTBO :=
TARGET_RECOVERY_PIXEL_FORMAT := BGRA_8888
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true

# Security patch level
VENDOR_SECURITY_PATCH := 2021-08-01

# Verified Boot
# [disabled: test-key AVB is pointless here and costs 69632 bytes of budget] BOARD_AVB_ENABLE := true
# [disabled: test-key AVB is pointless here and costs 69632 bytes of budget] BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
# [disabled: test-key AVB is pointless here and costs 69632 bytes of budget] BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
# [disabled: test-key AVB is pointless here and costs 69632 bytes of budget] BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
# [disabled: test-key AVB is pointless here and costs 69632 bytes of budget] BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
# [disabled: test-key AVB is pointless here and costs 69632 bytes of budget] BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

# Hack: prevent anti rollback
PLATFORM_SECURITY_PATCH := 2099-12-31
VENDOR_SECURITY_PATCH := 2099-12-31
PLATFORM_VERSION := 16.1.0

# TWRP Configuration
TW_THEME := portrait_hdpi
# Dropped: CJK/Sinhala fonts alone are 4.78 MB and the image was 3.83 MiB
# over the 24 MiB recovery partition.
TW_EXTRA_LANGUAGES := false
TW_SCREEN_BLANK_ON_BOOT := false
TW_NO_SCREEN_BLANK := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_USE_TOOLBOX := true

# --- NUU Tab 8 port fixes (radozea) ---
# This panel (gs716_wh_jd9365_cpt) returns mirrored+blue if a generic blank/
# unblank table is used, so never blank the screen.
# (TW_SCREEN_BLANK_ON_BOOT/TW_NO_SCREEN_BLANK set above.)

# Our own 4.19 kernel is built with CONFIG_RD_GZIP only (RD_LZ4/RD_LZMA unset),
# so force a gzip ramdisk rather than lz4 to keep the image bootable on either
# the stock prebuilt kernel or ours.
BOARD_RAMDISK_USE_LZ4 := false

# Size: the image was 903168 bytes over the 24 MiB recovery partition.
# These remove a self-contained cluster (verified: libssl is only used by
# libssh, which nothing uses; libncurses only by nano/bash) totalling 1.70 MB
# raw. We keep busybox/toolbox sh + vi, so the shell is unaffected.
TW_EXCLUDE_NANO := true
TW_EXCLUDE_BASH := true

# The generator omitted these, so TWRP had no battery %, no brightness slider
# and no CPU temp. NOTE: this panel's backlight registers as panel0-backlight
# on our own kernels, so verify /sys/class/leds on-device before trusting the
# lcd-backlight path below.
TW_CUSTOM_BATTERY_PATH  := /sys/class/power_supply/battery
TW_CUSTOM_CPU_TEMP_PATH := /sys/devices/virtual/thermal/thermal_zone0/temp
TW_BRIGHTNESS_PATH      := /sys/class/leds/lcd-backlight/brightness

# MTP MUST be excluded on this device. The kernel has no
# CONFIG_USB_CONFIGFS_F_MTP (verified from the stock zImage's embedded config),
# but TWRP compiles MTP in by default (Android.mk: ifeq ($(TW_EXCLUDE_MTP),)
# -> -DTW_HAS_MTP). TWRP then requests sys.usb.config=mtp,adb, creation of the
# mtp.gs0 function fails, and the gadget binds to musb-hdrc with a broken
# config -- UDC reads as bound while the host enumerates nothing. Only
# `adb sideload` worked, because that path configures its own function and
# ignores sys.usb.config.
TW_EXCLUDE_MTP := true
