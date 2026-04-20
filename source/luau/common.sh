#!/bin/bash -eu

LUAU_COMMIT="4ca11dbc3b31ddf27ee8ec1ab6c036676de9f240"
LUAU_REPO_URL="https://github.com/luau-lang/luau.git"

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
UPSTREAM_DIR="$SCRIPT_DIR/upstream"
BUILD_ROOT="$SCRIPT_DIR/build"

ensure_luau_source() {
	if [ ! -d "$UPSTREAM_DIR/.git" ]; then
		git clone "$LUAU_REPO_URL" "$UPSTREAM_DIR"
	fi

	git -C "$UPSTREAM_DIR" fetch --depth 1 origin "$LUAU_COMMIT"
	git -C "$UPSTREAM_DIR" checkout --force --detach "$LUAU_COMMIT"
}

config_name() {
	printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

copy_native_libs() {
	local build_dir="$1"
	local out_dir="$2"

	mkdir -p "$out_dir"
	cp "$build_dir/libLuau.Compiler.a" "$out_dir/"
	cp "$build_dir/libLuau.Ast.a" "$out_dir/"
	cp "$build_dir/libLuau.Common.a" "$out_dir/"
	cp "$build_dir/libLuau.VM.a" "$out_dir/"
}

build_wrapper_unix() {
	local cxx="$1"
	local cxxflags="$2"
	local out_dir="$3"
	local object_path="$4"

	$cxx -std=c++17 $cxxflags -I"$UPSTREAM_DIR/VM/include" -I"$UPSTREAM_DIR/Compiler/include" -c "$SCRIPT_DIR/odin_luau.cpp" -o "$object_path"
	ar rcs "$out_dir/libodin_luau.a" "$object_path"
}
