extends SceneTree
var count := 0
var failed := 0
var game

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, msg: String) -> void:
	count += 1
	if not ok:
		failed += 1
		print("FALHA: ",msg)

func frames(n: int) -> void:
	for i: int in n:
		await physics_frame

func run() -> void:
	game = load("res://scenes/worlds/midgard.tscn").instantiate()
	var path := "user://integracao_"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(path)
	game.archive = Archive.new(path)
	root.add_child(game)
	var p: Hero = game.hero
	var hud: Control = game.hud
	check(game.mode=="title","Menu de abertura")
	hud.action("new")
	check(game.mode=="play" and p.axe.visible and p.shield.visible,"Novo jogo")
	await frames(8)
	check(p.is_on_floor(),"Colisão no chão")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = Vector2(95,540)
	touch.index = 1
	hud._input(touch)
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = Vector2(95,475)
	hud._input(drag)
	await frames(45)
	touch.pressed = false
	hud._input(touch)
	await frames(12)
	check(p.position.z < game.initial.pos.z-1.5 and p.position.z > game.initial.pos.z-4.5 and hud.stick==Vector2.ZERO,"Joystick e desaceleração")
	check(game.valley.soil.marks >= 2,"Pisadas originadas pelo controle de toque")
	check(game.valley.grass_batches.size()>100 and game.valley.shrub_batches.size()>12 and game.valley.pine_batches.size()>30,"Instâncias das três bibliotecas")
	var stamp := game.valley.soil as Trampling
	var step_xz := Vector2(0,5)
	stamp.imprint(step_xz,Vector2.UP)
	var texel := Vector2i((step_xz-Trampling.ORIGIN)/Trampling.EXTENT*Vector2(Trampling.RESOLUTION))
	var imprint := stamp.field.get_pixelv(texel)
	check(imprint.r>.3 and imprint.g>.4,"Pressão e desenho da sola na textura")
	p.position = game.yrsa.position + Vector3(1.25,.10,.35)
	await frames(3)
	hud.action("use")
	check(game.mode=="talk","Conversa contextual")
	hud.action("trade")
	hud.action("root")
	check(p.bag.snapshot().coins==4,"Comércio")
	hud.action("back")
	hud.action("accept")
	check(game.story.stage==1,"Aceitação")
	p.position = game.finds[0].position + Vector3.UP*.12
	await frames(3)
	hud.action("use")
	check(game.story.loot == [0] and not game.finds[0].visible,"Coleta única")
	hud.action("bag")
	hud.chosen = p.bag.first("axe")
	hud.action("unequip")
	check(not p.axe.visible and p.stats.x==6,"Aparência e atributos")
	hud.action("equip")
	hud.action("back")
	check(p.axe.visible and p.stats.x==25 and p.lens.current,"Câmera após bolsa")
	var road := Vector2(4.25,19.1)
	p.position = Vector3(road.x,game.valley.foot_height(road.x,road.y)+.04,road.y)
	p.yaw = PI
	hud.stick = Vector2(0,-.92)
	await frames(220)
	hud.stick = Vector2.ZERO
	await frames(10)
	check(p.position.z > 29.5 and p.position.y > .70 and p.is_on_floor(),"Travessia física do cais em %s" % [p.position])
	var dock_position := p.position
	var river = game.valley.river
	check(game.target == -3 and game.prompt == "Explorar o Glomma", "Acesso ao Glomma no cais")
	hud.action("use")
	check(game.mode == "river" and river.camera.current, "Percurso do Glomma")
	hud.action("toggle")
	var start: Vector3 = river.camera.position
	await frames(4)
	check(river.camera.position.is_equal_approx(start), "Pausa no percurso")
	hud.action("forward")
	check(river.camera.position.distance_to(start) > 360, "Avanço pelo canal")
	hud.action("previous")
	check(river.camera.position.is_equal_approx(start), "Retorno ao primeiro trecho")
	river.seek(10000)
	check(not river.moving and river.progress == river.end_index, "Fim do percurso")
	hud.action("toggle")
	check(river.moving and river.progress == river.START, "Reinício do percurso")
	var original: int = game.q.index
	for i in 6:
		game.q.select(i)
		check(river.surface.get_shader_parameter("level") == game.q.choices[7] and
			river.surface.get_shader_parameter("reflection") == (game.q.choices[6] > 0),
			"Água e reflexos do perfil " + Quality.NAMES[i])
	game.q.select(original)
	hud.action("back")
	check(p.lens.current and game.mode == "play" and p.position == dock_position, "Volta ao cais sem mover o personagem")
	p.yaw = 0
	var foe: Sentry = game.foes[0]
	p.position = foe.position+Vector3(0,0,1.65)
	p.rig.rotation.y = PI
	p.blocked = true
	p.guard_time = .12
	check(p.receive(foe,25)=="Aparo perfeito" and foe.hurt>0,"Aparo")
	p.evasion = .2
	check(p.receive(foe,25)=="Esquiva","Invulnerabilidade")
	p.evasion = 0
	hud.action("hit")
	await frames(9)
	check(foe.hp == foe.max_hp,"Antecipação")
	await frames(20)
	check(foe.hp == foe.max_hp-25,"Apenas um impacto")
	await frames(10)
	hud.action("heavy")
	await frames(68)
	check(foe.hp==0 and 0 in game.story.dead,"Golpe pesado")
	var boss: Sentry = game.foes[1]
	p.position = boss.position + Vector3(0,0,1.95)
	p.rig.rotation.y = PI
	p.locked = boss
	await frames(5)
	for i: int in 8:
		if boss.hp<=0:
			break
		hud.action("heavy")
		await frames(83)
		if p.hp < 55:
			hud.action("heal")
	check(boss.hp==0 and p.hp>0 and p.bag.first("voice")!="" and game.story.stage==2,"Guardião e relíquia")
	p.position = game.yrsa.position + Vector3(1.25,.1,.35)
	await frames(4)
	hud.action("use")
	hud.action("accept")
	check(game.story.stage==3 and p.bag.first("voice")=="" and p.bag.first("ore")!="","Retorno e recompensa")
	var snap: Dictionary = game.snapshot()
	check(game.save(1),"Salvamento manual")
	game.restore(game.initial)
	game.restore(game.archive.load_slot(1))
	check(game.valley.soil.marks==0,"Pisadas limpas ao carregar outra sessão")
	check(game.story.stage==3 and game.story.dead==[0,1] and not game.finds[0].visible and p.bag.snapshot()==snap.bag,"Persistência da missão")
	print("INTEGRAÇÃO ",count," | FALHAS ",failed)
	quit(failed)
