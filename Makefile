TARGET := iphone:clang:latest:14.0
ARCHS = arm64
include $(THEOS)/makefiles/common.mk
LIBRARY_NAME = Welcome
Welcome_FILES = Welcome.m
Welcome_FRAMEWORKS = UIKit Foundation
Welcome_CFLAGS = -fobjc-arc
include $(THEOS_MAKE_PATH)/library.mk
