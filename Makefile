ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:15.0
THEOS_PACKAGE_SCHEME = rootless
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = ProMotionLock120
ProMotionLock120_FILES = Tweak.m
ProMotionLock120_CFLAGS = -fobjc-arc
ProMotionLock120_FRAMEWORKS = UIKit Metal MetalKit QuartzCore CoreFoundation
include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
