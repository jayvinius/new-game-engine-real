package main

import "core:c"
import "core:log"
import "core:strings"
import "luau"
import sg "sokol/gfx"

_ :: c

script_clear := [4]f32{0.1, 0.12, 0.16, 1.0}

load_script_config :: proc() {
	source_bytes, ok := read_entire_file("assets/main.luau", context.temp_allocator)
	if !ok {
		log.info("assets/main.luau not found, using default clear color")
		return
	}

	vm := luau.newstate()
	if vm == nil {
		log.error("Failed creating Luau VM")
		return
	}
	defer luau.close(vm)

	luau.openlibs(vm)
	luau.sandbox(vm)
	luau.sandboxthread(vm)
	register_jay_package(vm)

	compile_options := luau.Compile_Options{
		optimization_level = 1,
		debug_level = 1,
	}

	source_code := string(source_bytes)
	source_cstring := strings.clone_to_cstring(source_code, context.temp_allocator)
	bytecode_size: c.size_t
	bytecode := luau.compile(source_cstring, c.size_t(len(source_code)), &compile_options, &bytecode_size)
	if bytecode == nil {
		log.error("Failed compiling assets/main.luau")
		return
	}
	defer luau.free_bytecode(bytecode)

	if luau.load(vm, "=assets/main.luau", bytecode, bytecode_size, 0) != .OK {
		log_luau_error(vm, "Failed loading assets/main.luau")
		return
	}

	if luau.pcall(vm, 0, 1, 0) != .OK {
		log_luau_error(vm, "Failed running assets/main.luau")
		return
	}

	if luau.type(vm, -1) == .TABLE {
		apply_script_settings(vm)
		luau.pop(vm, 1)
	}
}

register_jay_package :: proc(vm: ^luau.State) {
	luau.set_package_function(vm, "jay", "log", jay_log)
	luau.set_package_function(vm, "jay", "is_web", jay_is_web)
	luau.set_package_function(vm, "jay", "set_clear_color", jay_set_clear_color)
}

apply_script_settings :: proc(vm: ^luau.State) {
	table_index := luau.absindex(vm, -1)
	field_type := luau.getfield(vm, table_index, "clear_color")
	defer luau.pop(vm, 1)
	if field_type != .TABLE {
		return
	}

	color := script_clear
	array_index := luau.absindex(vm, -1)
	for i in 0..<4 {
		component_type := luau.rawgeti(vm, array_index, c.int(i + 1))
		if component_type == .NUMBER || component_type == .INTEGER {
			color[i] = f32(luau.to_number(vm, -1))
		}
		luau.pop(vm, 1)
	}
	script_clear = color
}

script_clear_color :: proc() -> sg.Color {
	return {r = script_clear[0], g = script_clear[1], b = script_clear[2], a = script_clear[3]}
}

script_clear_color_array :: proc() -> [4]f32 {
	return script_clear
}

log_luau_error :: proc(vm: ^luau.State, message: string) {
	log.errorf("%v: %v", message, luau.to_string(vm, -1))
	luau.pop(vm, 1)
}

jay_log :: proc "c"(vm: ^luau.State) -> c.int {
	context = custom_context
	log.infof("[luau] %v", string(luau.checkstring(vm, 1)))
	return 0
}

jay_is_web :: proc "c"(vm: ^luau.State) -> c.int {
	context = custom_context
	luau.push_bool(vm, IS_WEB)
	return 1
}

jay_set_clear_color :: proc "c"(vm: ^luau.State) -> c.int {
	context = custom_context
	script_clear = {
		f32(luau.checknumber(vm, 1)),
		f32(luau.checknumber(vm, 2)),
		f32(luau.checknumber(vm, 3)),
		f32(luau.checknumber(vm, 4)),
	}
	return 0
}
