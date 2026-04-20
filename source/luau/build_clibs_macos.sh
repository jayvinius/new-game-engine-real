#!/bin/bash -eu

. "$(cd -- "$(dirname -- "$0")" && pwd)/common.sh"

ensure_luau_source

ARCH="$(uname -m)"
case "$ARCH" in
	arm64) PLATFORM_DIR="macos_arm64" ;;
	x86_64) PLATFORM_DIR="macos_x64" ;;
	*)
		echo "Unsupported macOS architecture: $ARCH" >&2
		exit 1
		;;
esac

build_config() {
	local config="$1"
	local build_dir="$BUILD_ROOT/$PLATFORM_DIR/$config"
	local out_dir="$SCRIPT_DIR/lib/$PLATFORM_DIR/$(config_name "$config")"
	local object_path="$build_dir/odin_luau.o"
	local cxxflags="-Winvalid-offsetof"

	case "$config" in
		Debug) cxxflags="$cxxflags -g" ;;
		Release) cxxflags="$cxxflags -O2 -DNDEBUG" ;;
	esac

	cmake -S "$UPSTREAM_DIR" -B "$build_dir" -DCMAKE_BUILD_TYPE="$config" -DLUAU_BUILD_CLI=OFF -DLUAU_BUILD_TESTS=OFF -DLUAU_WERROR=OFF
	cmake --build "$build_dir" --target Luau.Compiler Luau.VM --config "$config"
	copy_native_libs "$build_dir" "$out_dir"
	build_wrapper_unix clang++ "$cxxflags" "$out_dir" "$object_path"
}

build_config Debug
build_config Release
