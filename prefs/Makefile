ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:15.0
THEOS_PACKAGE_SCHEME = rootless
include $(THEOS)/makefiles/common.mk
BUNDLE_NAME = PM120Prefs
PM120Prefs_FILES = Controller.m
PM120Prefs_INSTALL_PATH = /Library/PreferenceBundles
PM120Prefs_CFLAGS = -fobjc-arc
PM120Prefs_FRAMEWORKS = UIKit Foundation CoreFoundation
# Supply only link metadata. The Settings process loads the system framework.
PM120Prefs_LDFLAGS += -F"$(CURDIR)/Stubs"
PM120Prefs_PRIVATE_FRAMEWORKS = Preferences
include $(THEOS_MAKE_PATH)/bundle.mk
