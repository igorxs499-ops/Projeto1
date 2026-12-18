extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var g = load("res://scenes/worlds/midgard.tscn").instantiate()
	root.add_child(g)
	g.q.select(2)
	for m: String in ["title","play","bag","inspect","settings","talk","trade","slots","river","forest","battle"]:
		if m=="inspect":
			g.hud.action("inspect")
		elif m=="river":
			g.screen("play")
			g.hero.position = Vector3(4.3,.99,28.4)
			g.hero.yaw = -.61
			g.hero.pivot.rotation.y = -.61
			g.hero.pitch = -.23
		elif m=="forest" or m=="battle":
			var z := -46.4 if m=="forest" else -48.3
			g.hero.position = Vector3(-1.6,g.valley.foot_height(-1.6,z)+.075,z)
			g.hero.yaw = 0
			g.hero.pivot.rotation.y = 0
			g.hero.pitch = -.075
		else:
			g.screen(m)
		g.hud.touch = m=="play" or m=="battle"
		for i: int in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var err := root.get_texture().get_image().save_png("res://documentation/capturas/"+m+".png")
		print(m," ",error_string(err))
	quit()
