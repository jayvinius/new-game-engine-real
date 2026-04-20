#!/bin/bash -eu

. "$(cd -- "$(dirname -- "$0")" && pwd)/common.sh"

ensure_luau_source

PLATFORM_DIR="wasm"

build_config() {
	local config="$1"
	local build_dir="$BUILD_ROOT/$PLATFORM_DIR/$config"
	local out_dir="$SCRIPT_DIR/lib/$PLATFORM_DIR/$(config_name "$config")"
	local object_path="$build_dir/odin_luau.o"
	local cxxflags=""

	case "$config" in
		Debug) cxxflags="-g" ;;
		Release) cxxflags="-O2 -DNDEBUG" ;;
	esac

	emcmake cmake -S "$UPSTREAM_DIR" -B "$build_dir" -DCMAKE_BUILD_TYPE="$config" -DLUAU_BUILD_CLI=OFF -DLUAU_BUILD_TESTS=OFF -DLUAU_WERROR=OFF
	cmake --build "$build_dir" --target Luau.Compiler Luau.VM --config "$config"
	copy_native_libs "$build_dir" "$out_dir"
	em++ -std=c++17 $cxxflags -I"$UPSTREAM_DIR/VM/include" -I"$UPSTREAM_DIR/Compiler/include" -c "$SCRIPT_DIR/odin_luau.cpp" -o "$object_path"
	emar rcs "$out_dir/libodin_luau.a" "$object_path"
}

build_config Debug
build_config Release
