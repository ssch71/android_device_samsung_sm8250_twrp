#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 The TWRP Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_PLATFORM := kona
DEVICE_PATH := device/samsung/gts7lwifi

$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, vendor/twrp/config/common.mk)
$(call inherit-product, $(DEVICE_PATH)/device.mk)

PRODUCT_DEVICE := gts7lwifi
PRODUCT_NAME := twrp_gts7lwifi
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-T870
PRODUCT_MANUFACTURER := samsung
PRODUCT_RELEASE_NAME := gts7lwifi
TARGET_OTA_ASSERT_DEVICE := gts7lwifi,gts7lwifixx
