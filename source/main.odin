package main

import "base:runtime"
import "core:log"
import "web"
import sapp "sokol/app"
import sg "sokol/gfx"
import sglue "sokol/glue"
import slog "sokol/log"
import stm "sokol/time"

// MATH helpers, should move these eventually
Mat4 :: matrix[4, 4]f32
Vec2 :: [2]f32
mat4_ortho :: proc(left, right, bottom, top, near, far: f32) -> Mat4 {
  rl := right - left
  tb := top - bottom
  fn := far - near
  return Mat4 {
    2 / rl, 0, 0, -(right + left)/rl,
    0, 2 / tb, 0, -(top + bottom)/tb,
    0, 0, 2 / fn, -(far + near)/fn,
    0, 0, 0, 1,
  }
}

mat4_translate :: proc(pos: Vec2) -> Mat4 {
  m := Mat4(1)
  m[0, 3] = pos.x
  m[1, 3] = pos.y 
  return m
}

mat4_scale :: proc(scale: f32) -> Mat4 {
  m := Mat4(1)
  m[0, 0] = scale
  m[1, 1] = scale
  return m
}

// 16x9 240p resolution
// NOTE(josh): this should adapt to the screen aspect ratio at some point
WORLD_WIDTH :: 426
WORLD_HEIGHT :: 240

_ :: web

IS_WEB :: ODIN_ARCH == .wasm32 || ODIN_ARCH == .wasm64p32

state: struct {
	pass_action: sg.Pass_Action,
	pip: sg.Pipeline,
	bind: sg.Bindings,
}

custom_context: runtime.Context

Camera :: struct {
  ortho: Mat4,
  position: Vec2,
}

GameState :: struct {
  camera: Camera,
  dt: f32,
  last_frame_time: u64,
}

g: ^GameState

main :: proc() {
	when IS_WEB {
		context.allocator = web.emscripten_allocator()
		runtime.init_global_temporary_allocator(1 * runtime.Megabyte)
	}

	context.logger = log.create_console_logger(lowest = .Info, opt = {.Level, .Short_File_Path, .Line, .Procedure})
	custom_context = context

	sapp.run({
		init_cb = init,
		frame_cb = frame,
		cleanup_cb = cleanup,
		width = 1280,
		height = 720,
		window_title = IS_WEB ? "Minimal Odin + Sokol + Luau" : "Minimal Odin + Sokol + Luau",
		icon = { sokol_default = true },
		logger = { func = slog.func },
		html5_update_document_title = true,
	})
}

init :: proc "c"() {
	context = custom_context

  g = new(GameState)
  stm.setup()
  g.camera = Camera{
    ortho = mat4_ortho(0, WORLD_WIDTH, 0, WORLD_HEIGHT, -5, 5),
    position = {0, 0},
  }

	sg.setup({
		environment = sglue.environment(),
		logger = { func = slog.func },
	})

	load_script_config()

	vertices := [?]f32 {
    -0.5, 0.5,
    0.5, 0.5,
    0.5, -0.5,
    -0.5, -0.5,
	}

	state.bind.vertex_buffers[0] = sg.make_buffer({
		data = {ptr = &vertices, size = size_of(vertices)},
	})

  indicies := [?]u16 {
    0, 1, 2, 0, 2, 3,
  }

  state.bind.index_buffer = sg.make_buffer({
    usage = {index_buffer = true},
    data = {ptr = &indicies, size = size_of(indicies)},
  })

	state.pip = sg.make_pipeline({
		shader = sg.make_shader(quad_shader_desc(sg.query_backend())),
    index_type = .UINT16,
		layout = {
			attrs = {
				ATTR_quad_pos = {format = .FLOAT2},
			},
		},
	})

	state.pass_action = {
		colors = {
			0 = {load_action = .CLEAR, clear_value = {0, 0, 0, 1}},
		},
	}
}

col :f32 = 0.0

frame :: proc "c"() {
	context = custom_context
	g.dt = f32(stm.sec(stm.laptime(&g.last_frame_time)))

	state.pass_action.colors[0].clear_value = script_clear_color()

	sg.begin_pass({action = state.pass_action, swapchain = sglue.swapchain()})
	sg.apply_pipeline(state.pip)
	sg.apply_bindings(state.bind)
  col += g.dt
  if col > 1 {
    col = 0.0
  }
  fs_params := Fs_Params {
    color = {col, 1.0, 0.0, 1.0},
  }
  view := g.camera.ortho * mat4_translate(-g.camera.position)
  mvp := view * mat4_scale(20)
  vs_params := Vs_Params{
    mvp = transmute([16]f32)mvp,
  }
  sg.apply_uniforms(UB_vs_params, {ptr = &vs_params, size = size_of(vs_params)})
  sg.apply_uniforms(UB_fs_params, {ptr = &fs_params, size = size_of(fs_params)})
	sg.draw(0, 6, 1)
	sg.end_pass()
	sg.commit()

	free_all(context.temp_allocator)
}

cleanup :: proc "c"() {
	context = custom_context
	sg.shutdown()
  free(g)

	when IS_WEB {
		runtime._cleanup_runtime()
	}
}
