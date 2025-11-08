module main 
import sokol.sapp
import sokol.gfx
import time

#include "@VMODROOT/fog_of_war.h" # # It should be generated with `v shader fog_of_war.glsl`

fn C.uniforms_shader_desc(gfx.Backend) &gfx.ShaderDesc // fog_of_war name comes from the name specified in the shader in @program

const vs_in_position_loc = C.ATTR_vs_position

const start = time.now()

@[heap]
struct App {
mut:
	win_height	f32
	win_width   f32

	bindings    gfx.Bindings
	pipeline    gfx.Pipeline
	pass_action gfx.PassAction
}

struct Vertex {
	x f32
	y f32
	z f32
}

fn main() {
	mut app := &App{}
	sapp.run(
		width:             800
		height:            600
		user_data:         app
		init_userdata_cb:  init
		frame_userdata_cb: frame
		event_userdata_cb: event
		high_dpi:          true
		window_title:      c'Shaders-uniforms'
	)
}

fn init(mut app App) {
	app.win_width 		= sapp.width()
	app.win_height 		= sapp.height()

	mut desc := sapp.create_desc()
	gfx.setup(&desc)

	vertices := [
		Vertex{-1, -1, 0.0}, Vertex{-1, 1, 0.0}, Vertex{1, 1, 0.0}, 
		Vertex{-1, -1, 0.0}, Vertex{1, 1, 0.0},  Vertex{1, -1, 0.0}
	]
	size := u32(vertices.len) * sizeof(Vertex)
	vertex_buffer_desc := &gfx.BufferDesc{
		size:  size
		data:  gfx.Range{
			ptr:  vertices.data
			size: size
		}
		label: c'triangle-vertices'
	}
	app.bindings.vertex_buffers[0] = gfx.make_buffer(vertex_buffer_desc)

	shader := gfx.make_shader(C.uniforms_shader_desc(gfx.query_backend()))
	mut pipeline_desc := &gfx.PipelineDesc{
		shader:         shader
		primitive_type: .triangles
		label:          c'triangle-pipeline'
	}

	pipeline_desc.layout.attrs[vs_in_position_loc] = gfx.VertexAttrDesc{
		buffer_index: vs_in_position_loc
		offset:       0
		format:       .float3
	}
	// pipeline_desc.layout.buffers[vs_in_position_loc] = VertexBufferLayoutState{ // optionnal, the array is tightly packed
	// 	stride: 3 * sizeof(f32)
	// }

	app.pipeline = gfx.make_pipeline(pipeline_desc)

	app.pass_action = gfx.create_clear_pass_action(0.2, 0.3, 0.3, 1.0)
}

fn event(mut e sapp.Event, mut app App) {
	app.win_width 		= sapp.width()
	app.win_height 		= sapp.height()
	
	if e.type == .key_down {
		if e.key_code == .escape {
			sapp.request_quit()
		}
	}
}

fn frame(mut app App) {
	pass := sapp.create_default_pass(app.pass_action)
	gfx.begin_pass(pass)
	// SOlO
	// gfx.apply_pipeline(app.pipeline)
	// gfx.apply_bindings(app.bindings)

	// uniform := [app.win_width, app.win_height, 0.0, 0.0,/**/ 0.5, 0.0, 0.0, 0.0]
	// data := gfx.Range{
	// 	ptr:  uniform.data
	// 	size: sizeof(f32) * u32(uniform.len)
	// }
	// gfx.apply_uniforms(.fs, C.SLOT_fs_params, data)

	// gfx.draw(vs_in_position_loc, 6, 1)
	// Mutl
	for i in 0..2{
		gfx.apply_pipeline(app.pipeline)
		gfx.apply_bindings(app.bindings)

		uniform := [app.win_width, app.win_height, 0.0 + i, 0.0,/**/ 0.5, 0.0, 0.0, 0.0]
		data := gfx.Range{
			ptr:  uniform.data
			size: sizeof(f32) * u32(uniform.len)
		}
		gfx.apply_uniforms(.fs, C.SLOT_fs_params, data)

		gfx.draw(vs_in_position_loc, 6, 1)
	}

	// Mult: bzr
	// init := [app.win_width, app.win_height, 0.0, 0.0,/**/ 0.5, 0.0, 0.0, 0.0]
	// init_size := sizeof(init)
	// bufdesc := gfx.BufferDesc{
	// 	size: init_size
	// 	usage: gfx.Usage.stream
	// }
	// mut buf := gfx.make_buffer(&bufdesc)
	// // panic(gfx.query_buffer_defaults(buf))

	// mut bindings := gfx.Bindings{}


	// for i in 0 .. 1 {
	// 	data := [app.win_width, app.win_height, i/2, 0.0,/**/ 0.5, 0.0, 0.0, 0.0]
	// 	num_bytes := sizeof(data)
	// 	offset := gfx.append_buffer(buf, &gfx.Range{ptr:&data, size:num_bytes })
	// 	gfx.apply_pipeline(app.pipeline)
	// 	bindings.vertex_buffer_offsets[0] = offset
	// 	gfx.apply_bindings(app.bindings)
	// 	gfx.apply_uniforms(buf)
	// 	gfx.draw(vs_in_position_loc, 6, 1)
	// }


	
	gfx.end_pass()
	gfx.commit()
}