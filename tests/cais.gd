extends SceneTree
## Cada perfil percorre as mesmas vistas por uma quantidade fixa de quadros.
const CAMERAS := [
	[Vector3(3.5, 3.7, 20), Vector3(-4, 1, 38)],
	[Vector3(4.2, 2.6, 35), Vector3(-21, 0.6, 55)],
	[Vector3(-18, 2.1, 32), Vector3(2, 0.35, 39)],
	[Vector3(2.4, 4.1, 18), Vector3(-1, 2.8, 3)]
]

func _initialize() -> void:
	call_deferred("measure")

func measure() -> void:
	var game = load("res://scenes/worlds/midgard.tscn").instantiate()
	root.add_child(game)
	game.screen("play")
	game.set_physics_process(false)
	game.hud.hide()
	var camera: Camera3D = game.preview_camera
	camera.current = true
	camera.fov = 60
	camera.far = 345
	var times: Array[float] = []
	var draws := 0
	var triangles := 0
	var memory := 0.0
	for cycle in 3:
		for view: Array in CAMERAS:
			for i in 12:
				camera.position = view[0] + Vector3.RIGHT * sin(i * PI / 12.0)
				camera.look_at(view[1])
				var start := Time.get_ticks_usec()
				await RenderingServer.frame_post_draw
				if cycle == 0 or i < 2:
					continue
				times.append((Time.get_ticks_usec() - start) / 1000.0)
				draws = maxi(draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
				triangles = maxi(triangles, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
				memory = maxf(memory, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0)
	times.sort()
	print("CAIS ", JSON.stringify({"profile": game.q.index, "n": times.size(),
		"p50": times[ceili(times.size() * .5) - 1], "p95": times[ceili(times.size() * .95) - 1],
		"max_draws": draws, "max_primitives": triangles, "peak_video_mib": memory}))
	quit()
