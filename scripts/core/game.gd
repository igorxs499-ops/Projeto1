extends Node3D

var valley := Valley.new()
var sound := Sound.new()
var hero := Hero.new()
var yrsa := Fighter.new()
var foes: Array[Sentry] = []
var finds: Array[Node3D] = []
var q := Quality.new()
var story := Crossing.new()
var archive := Archive.new()
var hud: Control
var mode := "title"
var back := "title"
var pending := {}
var notice := ""
var notice_t := 0.0
var prompt := ""
var target := -1
var goal_pos := Vector3.ZERO
var bench := false
var gauge := Gauge.new()
var bench_length := 30.0
var prev_usec := 0
var frame := 0
var args := OS.get_cmdline_user_args()
var saved: Array[Dictionary] = []
var initial := {}
var mannequin := Node3D.new()
var double: Node3D
var object_mesh: Node3D
var stage_light := OmniLight3D.new()
var preview_camera := Camera3D.new()

func _ready() -> void:
	q.read()
	add_child(valley)
	add_child(sound)
	add_child(hero)
	hero.setup(sound)
	hero.position = valley.landmark("spawn")
	add_child(yrsa)
	yrsa.build(sound,Color("396160"),.97)
	yrsa.axe.visible = false
	yrsa.shield.visible = false
	yrsa.position = valley.landmark("yrsa")
	yrsa.rig.rotation.y = .47
	for i: int in 2:
		var foe := Sentry.new()
		foes.append(foe)
		add_child(foe)
		foe.setup(sound,valley.landmark("boss" if i==1 else "minor"),i==1)
	_pickups()
	add_child(preview_camera)
	add_child(mannequin)
	mannequin.position.y = 180
	mannequin.visible = false
	stage_light.position = Vector3(-1,181.5,1.35)
	stage_light.omni_range = 4
	stage_light.light_color = Color("ffe6cc")
	stage_light.light_energy = 1.16
	stage_light.visible = false
	add_child(stage_light)
	var background := MeshInstance3D.new()
	var plane := QuadMesh.new()
	plane.size = Vector2(35,18)
	var bg := StandardMaterial3D.new()
	bg.albedo_color = Color("0c1b25")
	bg.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plane.material = bg
	background.mesh = plane
	background.position = Vector3(0,180,-4)
	add_child(background)
	preview_camera.fov = 38
	goal_pos = yrsa.position
	initial = snapshot()
	var canvas := CanvasLayer.new()
	add_child(canvas)
	hud = preload("res://scripts/core/interface.gd").new()
	hud.game = self
	canvas.add_child(hud)
	q.changed.connect(_apply)
	for arg: String in args:
		if arg.begins_with("--profile="):
			q.select(clampi(arg.get_slice("=",1).to_int(),0,5))
		if arg.begins_with("--seconds="):
			bench_length = clampf(arg.get_slice("=",1).to_float(),3,7200)
	_apply()
	refresh_slots()
	if args.has("--play") or args.has("--touch"):
		screen("play")
	if args.has("--bench") or name == "Benchmark":
		start_bench(bench_length)

func _apply() -> void:
	q.apply(get_viewport())
	valley.quality(q)
	hero.lens.far = maxf(q.get_value(3),345.0)
	if hud:
		hud.queue_redraw()

func refresh_slots() -> void:
	saved.clear()
	for i: int in 3:
		saved.append(archive.load_slot(i))

func screen(next: String) -> void:
	if next == "river":
		valley.river.begin()
	elif mode == "river":
		hero.lens.current = true
	if next == "bag":
		inspect("")
		preview_camera.current = true
		stage_light.visible = true
	elif mode == "bag":
		hero.lens.current = true
		stage_light.visible = false
		mannequin.visible = false
	if next in ["title","slots"]:
		refresh_slots()
	mode = next
	pending.clear()
	if hud:
		hud.reset_input()
		hud.queue_redraw()

func inspect(code: String) -> void:
	for n: Node in mannequin.get_children():
		n.queue_free()
	mannequin.visible = true
	mannequin.rotation.y = -.26
	if code=="":
		double = hero.rig.duplicate()
		double.rotation = Vector3.ZERO
		mannequin.add_child(double)
		double.get_node("Vigia/Body").rotation = Vector3.ZERO
		double.get_node("Vigia/HipR").rotation = Vector3.ZERO
		double.get_node("Vigia/HipL").rotation = Vector3.ZERO
		double.get_node("Vigia/Body/ArmR").rotation = Vector3(0,0,-.19)
		double.get_node("Vigia/Body/ArmL").rotation = Vector3(0,0,.19)
	else:
		object_mesh = Bag.CATALOG[code].model.instantiate()
		mannequin.add_child(object_mesh)
		object_mesh.rotation.y = -1.25
		object_mesh.scale = Vector3.ONE*1.64
		object_mesh.position.y = .08 if code=="axe" else .97
		if code=="shield":
			object_mesh.rotation.y = -.36
	preview_camera.fov = 38
	preview_camera.position = mannequin.position+Vector3(0,1.14,3.9)
	preview_camera.look_at(mannequin.position+Vector3.UP*.94,Vector3.UP)
	preview_camera.h_offset = 821.0 / get_viewport().get_visible_rect().size.y * 3.9 * tan(deg_to_rad(19.0))

func notify_info(msg: String) -> void:
	notice = msg
	notice_t = 2.4

func _pickups() -> void:
	for point: Array in valley.plan.finds:
		var item: Node3D = preload("res://assets/vegetation/raiz.glb").instantiate() if finds.size()%2==0 else preload("res://assets/environments/ferro.glb").instantiate()
		item.position = Valley.vector(point)
		item.scale = Vector3.ONE*1.38
		add_child(item)
		finds.append(item)

func snapshot() -> Dictionary:
	return {"version":Archive.VERSION,"time":Time.get_datetime_string_from_system(false,true),
		"area":"salfrio-v2","pos":hero.position,"hp":hero.hp,"bag":hero.bag.snapshot(),"quest":story.stage,
		"dead":story.dead.duplicate(),"loot":story.loot.duplicate()}

func save(slot: int) -> bool:
	if bench or mode == "title" or hero.hp<=0:
		return false
	var ok := archive.store(slot,snapshot())
	if not ok or slot>0:
		notify_info("Jogo salvo" if ok else "Falha ao salvar. Verifique o espaço ou a versão.")
	return ok

func restore(data: Dictionary) -> void:
	if not archive.valid(data):
		notify_info("Arquivo ausente ou incompatível")
		return
	hero.bag.restore(data.bag)
	hero.hp = data.hp
	hero.position = data.pos if data.get("area") == "salfrio-v2" else valley.landmark("spawn")
	valley.soil.clear()
	hero.velocity = Vector3.ZERO
	hero.stamina = 100
	hero.yaw = 0
	hero.pitch = -.09
	hero.pivot.rotation.y = 0
	hero.rig.rotation.y = PI
	hero.strike = 0
	hero.hurt = 0
	hero.evasion = 0
	hero.locked = null
	story.stage = data.quest
	story.dead = data.dead.duplicate()
	story.loot = data.loot.duplicate()
	for i: int in finds.size():
		finds[i].visible = i not in story.loot
	for i: int in foes.size():
		var foe := foes[i]
		foe.hp = 0 if i in story.dead else foe.max_hp
		foe.visible = foe.hp>0
		foe.collision_layer = 2 if foe.visible else 0
		foe.position = foe.home
		foe.rig.rotation.y = 0
		foe.alert = false
		foe.hurt = 0
		foe.strike = 0
		foe.rest = 0
		foe.stagger = 0
	screen("play")
	notice_t = 0

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED and mode == "play" and is_node_ready():
		save(0)
		screen("pause")
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and hud:
		hud.action("back")

func interaction() -> void:
	if target == -3:
		screen("river")
	elif target == -2:
		screen("talk")
	elif target>=0 and finds[target].visible:
		var code := "root" if target%2==0 else "ore"
		if hero.bag.transact([["add",code,2]]):
			story.loot.append(target)
			finds[target].visible = false
			sound.play_at("eco",hero.position)
			notify_info("+2   "+Bag.CATALOG[code].title)
			save(0)
		else:
			notify_info("Sem espaço na bolsa")
	else:
		notify_info("Aproxime-se do alvo")

func nearby_foe(radius: float) -> Sentry:
	var best: Sentry
	for foe: Sentry in foes:
		var d := foe.position.distance_to(hero.position)
		if foe.hp>0 and d < radius:
			best = foe
			radius = d
	return best

func _physics_process(dt: float) -> void:
	if mode != "play" or bench:
		return
	var input: Vector2 = hud.direction()
	var previous := hero.position
	hero.walk(dt,input,pending,hud.guard(),hud.sprint())
	valley.walk(previous,hero.position,hero.is_on_floor())
	pending.clear()
	yrsa.pose(dt,0)
	var gap := hero.position.distance_to(yrsa.position)
	if gap<4:
		yrsa.rig.rotation.y = lerp_angle(yrsa.rig.rotation.y,atan2(hero.position.x-yrsa.position.x,hero.position.z-yrsa.position.z),dt*4)
	target = -2 if gap<2.85 else -1
	prompt = "Falar com Yrsa" if target == -2 else ""
	if valley.river.can_view(hero.position):
		target = -3
		prompt = "Explorar o Glomma"
	for i: int in finds.size():
		if finds[i].visible and finds[i].position.distance_to(hero.position)<1.94:
			target = i
			prompt = "Colher raiz" if i%2==0 else "Coletar ferro"
	goal_pos = foes[1].position if story.stage==1 else yrsa.position
	var attacking := hero.active_hit()
	for i: int in foes.size():
		var foe := foes[i]
		if foe.hp<=0:
			continue
		if attacking and hero.reaches(foe,2.78 if hero.heavy else 2.4,.24):
			foe.take_hit(hero)
			if foe.hp<=0:
				if story.defeat(i,hero.bag):
					notify_info("Voz de âmbar recuperada" if foe.boss else "O caminho está livre")
					save(0)
				else:
					foe.hp = 1
					foe.visible = true
					foe.collision_layer = 2
					notify_info("Libere espaço para a pedra")
				continue
		var feedback := foe.step(dt,hero)
		if feedback != "":
			notify_info(feedback)
		if hero.hp<=0:
			screen("dead")
			return
	if hero.position.y < .23:
		hero.position = initial.pos
		hero.velocity = Vector3.ZERO

func start_bench(seconds: float) -> void:
	bench = true
	bench_length = seconds
	gauge = Gauge.new()
	screen("bench")
	preview_camera.h_offset = 0
	preview_camera.current = true
	preview_camera.fov = 56

func _process(dt: float) -> void:
	var now := Time.get_ticks_usec()
	var real_dt := (now-prev_usec)*.000001 if prev_usec>0 else dt
	prev_usec = now
	notice_t = maxf(0,notice_t-dt)
	if mode == "river":
		valley.river.travel(dt)
	if mode in ["play", "river"] or bench:
		q.sample(real_dt)
	if mode == "title":
		hero.pose(dt,0)
		hero.arm.rotation.x = -.06
		hero.pivot.rotation.y = -.12
	if mode == "bag" and is_instance_valid(double):
		double.get_node("Vigia/Body/ArmR/ElbowR/HandR/MachadoEquipado").visible = hero.axe.visible
		double.get_node("Vigia/Body/ArmL/ElbowL/HandL/EscudoEquipado").visible = hero.shield.visible
	if bench:
		gauge.tick()
		var t := gauge.measured*.29
		var x := 2.1*sin(t)
		var z := -4+22*cos(t*.65)
		preview_camera.position = Vector3(x,valley.foot_height(x,z)+2.75+.78*cos(t),z)
		preview_camera.look_at(Vector3(0,valley.foot_height(0,z-12)+1.25,z-12),Vector3.UP)
		if gauge.measured >= bench_length and gauge.times.size()>0:
			end_bench()
	hud.queue_redraw()
	frame += 1
	if frame == 6 and args.has("--capture"):
		capture()

func capture() -> void:
	await RenderingServer.frame_post_draw
	var path := "user://"+mode+".png"
	var err := get_viewport().get_texture().get_image().save_png(path)
	print(ProjectSettings.globalize_path(path)," ",error_string(err))
	get_tree().quit(err)

func end_bench() -> void:
	var report := gauge.report(q,get_viewport().size)
	var file := FileAccess.open("user://benchmark.json",FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report,"  "))
		file.close()
	print("MEDICAO ",JSON.stringify(report))
	bench = false
	hero.lens.current = true
	screen("result")
	if args.has("--bench"):
		get_tree().quit()
