#
# Copyright (C) 2026 The Android Open Source Project
# Copyright (C) 2026 The TWRP Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_PLATFORM := kona
DEVICE_PATH := device/samsung/c1q

$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, vendor/twrp/config/common.mk)
$(call inherit-product, $(DEVICE_PATH)/device.mk)

PRODUCT_DEVICE := c1q
PRODUCT_NAME := twrp_c1q
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-N981N
PRODUCT_MANUFACTURER := samsung
PRODUCT_RELEASE_NAME := c1q
TARGET_OTA_ASSERT_DEVICE := c1q,c1qksw
