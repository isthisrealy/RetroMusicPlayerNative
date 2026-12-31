TARGET := iphone:clang:9.3:9.0
SDKVERSION = 9.3
ARCHS := armv7
PACKAGE_FORMAT := ipa

include $(THEOS)/makefiles/common.mk

APPLICATION_NAME = RetroMusic

RetroMusic_FILES = \
    Source/main.m \
    Source/AppDelegate.m \
    Source/MainViewController.m \
    Source/TabBarController.m \
    Source/AppStyle.m \
    Source/MusicLibrary.m \
    Source/AudioPlayer.m \
    Source/NowPlayingViewController.m \
    Source/PlaylistLibrary.m \
    Source/PlaylistViewController.m

RetroMusic_FRAMEWORKS = UIKit Foundation AVFoundation
RetroMusic_CFLAGS = -fobjc-arc -Wno-error=deprecated-module-dot-map
RetroMusic_RESOURCE_FILES = Info.plist

include $(THEOS_MAKE_PATH)/application.mk




