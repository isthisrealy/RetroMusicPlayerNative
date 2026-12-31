TARGET := iphone:clang:latest:9.0
ARCHS := armv7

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

RetroMusic_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/application.mk
