.PHONY: help shaders desktop web run

UNAME := $(shell uname -ma)
SHDC_PLATFORM := linux
SHDC_ARCH :=

ifneq (,$(findstring Darwin,$(UNAME)))
SHDC_PLATFORM := osx
endif

ifneq (,$(findstring arm64,$(UNAME)))
SHDC_ARCH := _arm64
endif

SHDC := sokol-shdc/$(SHDC_PLATFORM)$(SHDC_ARCH)/sokol-shdc

help:
	@printf "Available targets:\n"
	@printf "  make shaders   Compile source/shader.glsl into source/shader.odin\n"
	@printf "  make desktop   Build the desktop app\n"
	@printf "  make web       Build the web app\n"
	@printf "  make run       Build the desktop app, then run it\n"

shaders:
	$(SHDC) -i source/shader.glsl -o source/shader.odin -l glsl300es:hlsl4:metal_macos:glsl430 -f sokol_odin

desktop:
	./build_desktop.sh

web:
	./build_web.sh

run: desktop
	./build/desktop/game_desktop.bin
