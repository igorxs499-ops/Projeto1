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
	check(p.position.z<14.5 and p.position.z>12 and hud.stick==Vector2.ZERO,"Joystick e desaceleração")
	p.position = Vector3(-1,.03,12)
	await frames(3)
	hud.action("use")
	check(game.mode=="talk","Conversa contextual")
	hud.action("trade")
	hud.action("root")
	check(p.bag.snapshot().coins==4,"Comércio")
	hud.action("back")
	hud.action("accept")
	check(game.story.stage==1,"Aceitação")
	p.position = Vector3(2,.03,8)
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
	p.position = Vector3(.1,.02,-2.2)
	hud.stick = Vector2(0,-.92)
	await frames(204)
	hud.stick = Vector2.ZERO
	await frames(10)
	check(p.position.z < -12 and p.position.y>-.15,"Travessia física da ponte")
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
	p.position = Vector3(-1,.04,12)
	await frames(4)
	hud.action("use")
	hud.action("accept")
	check(game.story.stage==3 and p.bag.first("voice")=="" and p.bag.first("ore")!="","Retorno e recompensa")
	var snap: Dictionary = game.snapshot()
	check(game.save(1),"Salvamento manual")
	game.restore(game.initial)
	game.restore(game.archive.load_slot(1))
	check(game.story.stage==3 and game.story.dead==[0,1] and not game.finds[0].visible and p.bag.snapshot()==snap.bag,"Persistência da missão")
	print("INTEGRAÇÃO ",count," | FALHAS ",failed)
	quit(failed)
