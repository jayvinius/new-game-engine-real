package luau

import "core:c"

_ :: c

DEBUG :: #config(LUAU_DEBUG, ODIN_DEBUG)

when ODIN_OS == .Darwin {
	when ODIN_ARCH == .arm64 {
		when DEBUG {
			@(extra_linker_flags="-lc++")
			foreign import luau_clib {
				"lib/macos_arm64/debug/libodin_luau.a",
				"lib/macos_arm64/debug/libLuau.Compiler.a",
				"lib/macos_arm64/debug/libLuau.Ast.a",
				"lib/macos_arm64/debug/libLuau.Common.a",
				"lib/macos_arm64/debug/libLuau.VM.a",
			}
		} else {
			@(extra_linker_flags="-lc++")
			foreign import luau_clib {
				"lib/macos_arm64/release/libodin_luau.a",
				"lib/macos_arm64/release/libLuau.Compiler.a",
				"lib/macos_arm64/release/libLuau.Ast.a",
				"lib/macos_arm64/release/libLuau.Common.a",
				"lib/macos_arm64/release/libLuau.VM.a",
			}
		}
	} else when ODIN_ARCH == .amd64 {
		when DEBUG {
			@(extra_linker_flags="-lc++")
			foreign import luau_clib {
				"lib/macos_x64/debug/libodin_luau.a",
				"lib/macos_x64/debug/libLuau.Compiler.a",
				"lib/macos_x64/debug/libLuau.Ast.a",
				"lib/macos_x64/debug/libLuau.Common.a",
				"lib/macos_x64/debug/libLuau.VM.a",
			}
		} else {
			@(extra_linker_flags="-lc++")
			foreign import luau_clib {
				"lib/macos_x64/release/libodin_luau.a",
				"lib/macos_x64/release/libLuau.Compiler.a",
				"lib/macos_x64/release/libLuau.Ast.a",
				"lib/macos_x64/release/libLuau.Common.a",
				"lib/macos_x64/release/libLuau.VM.a",
			}
		}
	} else {
		#panic("Luau bindings support macOS arm64 and x64 only")
	}
} else when ODIN_OS == .Linux {
	when DEBUG {
		@(extra_linker_flags="-lstdc++")
		foreign import luau_clib {
			"lib/linux_x64/debug/libodin_luau.a",
			"lib/linux_x64/debug/libLuau.Compiler.a",
			"lib/linux_x64/debug/libLuau.Ast.a",
			"lib/linux_x64/debug/libLuau.Common.a",
			"lib/linux_x64/debug/libLuau.VM.a",
		}
	} else {
		@(extra_linker_flags="-lstdc++")
		foreign import luau_clib {
			"lib/linux_x64/release/libodin_luau.a",
			"lib/linux_x64/release/libLuau.Compiler.a",
			"lib/linux_x64/release/libLuau.Ast.a",
			"lib/linux_x64/release/libLuau.Common.a",
			"lib/linux_x64/release/libLuau.VM.a",
		}
	}
} else when ODIN_OS == .Windows {
	when DEBUG {
		foreign import luau_clib {
			"lib/windows_x64/debug/odin_luau.lib",
			"lib/windows_x64/debug/Luau.Compiler.lib",
			"lib/windows_x64/debug/Luau.Ast.lib",
			"lib/windows_x64/debug/Luau.Common.lib",
			"lib/windows_x64/debug/Luau.VM.lib",
		}
	} else {
		foreign import luau_clib {
			"lib/windows_x64/release/odin_luau.lib",
			"lib/windows_x64/release/Luau.Compiler.lib",
			"lib/windows_x64/release/Luau.Ast.lib",
			"lib/windows_x64/release/Luau.Common.lib",
			"lib/windows_x64/release/Luau.VM.lib",
		}
	}
} else when ODIN_ARCH == .wasm32 || ODIN_ARCH == .wasm64p32 {
	// Feed the generated Luau static libraries into the final `em++` link step.
	foreign import luau_clib { "env.o" }
} else {
	#panic("Luau bindings are not configured for this target")
}

MULTRET :: -1

Status :: enum c.int {
	OK = 0,
	YIELD,
	ERRRUN,
	ERRSYNTAX,
	ERRMEM,
	ERRERR,
	BREAK,
}

Type :: enum c.int {
	TNONE = -1,
	NIL = 0,
	BOOLEAN = 1,
	LIGHTUSERDATA,
	NUMBER,
	INTEGER,
	VECTOR,
	STRING,
	TABLE,
	FUNCTION,
	USERDATA,
	THREAD,
	BUFFER,
	PROTO,
	UPVAL,
	DEADKEY,

	COUNT = PROTO,
}

State :: struct {}
C_Function :: #type proc "c" (L: ^State) -> c.int

Compile_Options :: struct {
	optimization_level: c.int,
	debug_level: c.int,
	type_info_level: c.int,
	coverage_level: c.int,
	vector_lib: cstring,
	vector_ctor: cstring,
	vector_type: cstring,
}

@(default_calling_convention="c", link_prefix="odin_luau_")
foreign luau_clib {
	newstate :: proc() -> ^State ---
	close :: proc(L: ^State) ---
	openlibs :: proc(L: ^State) ---
	sandbox :: proc(L: ^State) ---
	sandboxthread :: proc(L: ^State) ---
	set_global_function :: proc(L: ^State, name: cstring, fn: C_Function) ---
	set_package_function :: proc(L: ^State, package_name, function_name: cstring, fn: C_Function) ---

	compile :: proc(source: cstring, size: c.size_t, options: ^Compile_Options, out_size: ^c.size_t) -> [^]u8 ---
	free_bytecode :: proc(data: rawptr) ---

	absindex :: proc(L: ^State, idx: c.int) -> c.int ---
	getglobal :: proc(L: ^State, name: cstring) -> Type ---
	load :: proc(L: ^State, chunk_name: cstring, data: [^]u8, size: c.size_t, env: c.int) -> Status ---
	pcall :: proc(L: ^State, nargs, nresults, errfunc: c.int) -> Status ---
	gettop :: proc(L: ^State) -> c.int ---
	settop :: proc(L: ^State, idx: c.int) ---
	type :: proc(L: ^State, idx: c.int) -> Type ---
	typename :: proc(L: ^State, tp: c.int) -> cstring ---
	getfield :: proc(L: ^State, idx: c.int, k: cstring) -> Type ---
	rawgeti :: proc(L: ^State, idx, n: c.int) -> Type ---
	pushnumber :: proc(L: ^State, value: c.double) ---
	pushboolean :: proc(L: ^State, value: c.int) ---
	pushstring :: proc(L: ^State, value: cstring) ---
	checknumber :: proc(L: ^State, arg: c.int) -> c.double ---
	checkstring :: proc(L: ^State, arg: c.int) -> cstring ---
	tonumberx :: proc(L: ^State, idx: c.int, isnum: ^c.int) -> c.double ---
	toboolean :: proc(L: ^State, idx: c.int) -> c.int ---
	tolstring :: proc(L: ^State, idx: c.int, len: ^c.size_t) -> cstring ---
}

pop :: #force_inline proc(L: ^State, #any_int n: c.int) {
	settop(L, -n - 1)
}

to_number :: #force_inline proc(L: ^State, idx: c.int) -> c.double {
	return tonumberx(L, idx, nil)
}

push_bool :: #force_inline proc(L: ^State, value: bool) {
	pushboolean(L, c.int(value))
}

to_string :: proc(L: ^State, idx: c.int) -> string {
	data := tolstring(L, idx, nil)
	if data == nil {
		return ""
	}
	return string(data)
}

type_name :: proc(L: ^State, tp: Type) -> string {
	name := typename(L, c.int(tp))
	if name == nil {
		return "unknown"
	}
	return string(name)
}
