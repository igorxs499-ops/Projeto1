extends Control

const HEAD := preload("res://assets/ui/Cinzel.ttf")
const BODY := preload("res://assets/ui/Lato.ttf")
const EMBLEM := preload("res://assets/ui/selo.svg")
const GOLD := Color("ebcc92")
const WHITE := Color("f4f1e8")
const MUTED := Color("b4c6cc")
const INK := Color("0b151df7")
const LIGHT := Color("24343de8")
const TEAL := Color("7ad4cc")
const RANK := ["Comum","Incomum","Raro","Épico","Lendário","Mítico","Divino"]
const SHORT := {KEY_I:"bag",KEY_ESCAPE:"back",KEY_E:"use",KEY_SPACE:"jump",KEY_Q:"dodge",KEY_F:"hit",KEY_R:"heavy",KEY_H:"heal",KEY_TAB:"lock",KEY_P:"pause",KEY_ENTER:"confirm"}
const PAD := {JOY_BUTTON_A:"jump",JOY_BUTTON_B:"dodge",JOY_BUTTON_X:"hit",JOY_BUTTON_Y:"use",JOY_BUTTON_RIGHT_SHOULDER:"heavy",JOY_BUTTON_START:"back",JOY_BUTTON_BACK:"bag",JOY_BUTTON_RIGHT_STICK:"lock",JOY_BUTTON_DPAD_UP:"heal"}
var game
var zones := {}
var touch := false
var finger := -1
var stick := Vector2.ZERO
var stick_base := Vector2.ZERO
var gaze := -1
var held := {}
var mouse_drag := false
var focus_index := -1
var chosen := ""
var favorites := false
var grad := GradientTexture2D.new()
var view_scroll := 0
var hover := Vector2(-100,-100)
var inspecting := false
var new_confirm := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile") or game.args.has("--touch")
	var fade := Gradient.new()
	grad.width = 256
	grad.height = 4
	fade.colors = PackedColorArray([Color("040e18f5"),Color("07121cee"),Color("08132000")])
	fade.offsets = PackedFloat32Array([0.0,0.26,1.0])
	grad.gradient = fade
	grad.fill_to = Vector2(1,0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func reset_input() -> void:
	stick = Vector2.ZERO
	finger = -1
	gaze = -1
	held.clear()
	mouse_drag = false
	focus_index = -1
	zones.clear()
	new_confirm = false

func direction() -> Vector2:
	var v := Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
	var pad := Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
	return (v+stick+(pad if pad.length()>.18 else Vector2.ZERO)).limit_length()

func guard() -> bool:
	return held.values().has("guard") or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_key_pressed(KEY_G) or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_SHOULDER)

func sprint() -> bool:
	return Input.is_key_pressed(KEY_SHIFT) or stick.length()>.96 or Input.is_joy_button_pressed(0,JOY_BUTTON_LEFT_STICK)

func _process(dt: float) -> void:
	if game.mode in ["play", "river"]:
		var aim := Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y))
		if aim.length()>.2:
			look(aim*dt*620)

func look(delta: Vector2) -> void:
	if game.mode == "river":
		game.valley.river.look(delta * game.q.sensitivity)
	elif game.mode=="bag":
		game.mannequin.rotate_y(delta.x*.011)
	elif game.mode=="play":
		game.hero.yaw -= delta.x*.004*game.q.sensitivity
		game.hero.pitch = clampf(game.hero.pitch-delta.y*.003*game.q.sensitivity,-1.04,.46)

func hit_at(pos: Vector2) -> String:
	for k: String in zones:
		if zones[k].has_point(pos):
			return k
	return ""

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_UP,KEY_DOWN] and game.mode!="play":
			navigate(-1 if e.keycode==KEY_UP else 1)
		elif SHORT.has(e.keycode):
			action(SHORT[e.keycode])
	if e is InputEventJoypadButton and e.pressed:
		if game.mode!="play" and e.button_index in [JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_UP,JOY_BUTTON_A,JOY_BUTTON_B]:
			match e.button_index:
				JOY_BUTTON_A: action("confirm")
				JOY_BUTTON_B: action("back")
				_: navigate(-1 if e.button_index==JOY_BUTTON_DPAD_UP else 1)
		elif PAD.has(e.button_index):
			action(PAD[e.button_index])
	if e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION:
		if e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			var k := hit_at(e.position)
			if k!="":
				action(k)
			elif game.mode=="play":
				action("hit")
			elif game.mode=="bag":
				mouse_drag = true
		elif e.button_index == MOUSE_BUTTON_MIDDLE or e.button_index==MOUSE_BUTTON_LEFT:
			mouse_drag = e.pressed
	if e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION:
		hover = e.position
		if mouse_drag or (game.mode=="play" and e.button_mask & MOUSE_BUTTON_MASK_RIGHT):
			look(e.relative)
	if e is InputEventScreenTouch:
		touch = true
		if e.pressed:
			var key := hit_at(e.position)
			if key!="":
				held[e.index] = key
				action(key)
			elif e.position.x < size.x*.42 and finger < 0 and game.mode=="play":
				finger = e.index
				stick_base = e.position
			elif gaze < 0:
				gaze = e.index
		else:
			held.erase(e.index)
			if e.index==finger:
				finger = -1
				stick = Vector2.ZERO
			if e.index==gaze:
				gaze = -1
	if e is InputEventScreenDrag:
		if e.index==finger:
			stick = ((e.position-stick_base)/(85*game.q.touch_scale)).limit_length()
		elif e.index==gaze:
			look(e.relative)

func navigate(step: int) -> void:
	if zones.size()>0:
		focus_index = posmod(focus_index+step,zones.size())

func action(k: String) -> void:
	var g = game
	var mode: String = g.mode
	var bag: Bag = g.hero.bag
	if k=="confirm":
		if zones.size()>0 and mode!="play":
			action(zones.keys()[maxi(focus_index,0)%zones.size()])
		return
	if k=="back" or k=="pause":
		match mode:
			"play": g.screen("pause")
			"pause","bag","talk","river": g.screen("play")
			"settings","slots","result","credits": g.screen(g.back)
			"bench": g.end_bench()
			"trade": g.screen("talk")
			"dead": g.screen("title")
			"title": new_confirm = false
		return
	if mode == "river":
		match k:
			"previous": g.valley.river.seek(-50.0)
			"forward": g.valley.river.seek(50.0)
			"toggle", "use": g.valley.river.toggle()
		return
	if k=="bag" and mode in ["bag","play"]:
		chosen = ""
		inspecting = false
		favorites = false
		g.screen("bag" if mode=="play" else "play")
		return
	if mode=="play":
		match k:
			"jump","dodge","hit","heavy": g.pending[k] = true
			"use": g.interaction()
			"heal":
				if not g.hero.use_root():
					g.notify_info("Vida cheia ou sem raiz")
			"lock":
				g.hero.locked = g.nearby_foe(15) if not g.hero.locked else null
				if not g.hero.locked:
					g.notify_info("Sem alvo fixado")
		return
	if k.begins_with("row"):
		chosen = k.trim_prefix("row")
		game.inspect("")
		inspecting = false
		return
	if k.begins_with("slot"):
		var idx := k.trim_prefix("slot").to_int()
		g.restore(g.saved[idx])
		return
	if k.begins_with("save"):
		g.save(k.trim_prefix("save").to_int())
		g.refresh_slots()
		return
	if k.begins_with("profile"):
		g.q.select(k.trim_prefix("profile").to_int())
		g.q.persist()
		return
	if k.begins_with("set"):
		g.q.cycle(k.trim_prefix("set").to_int())
		g.q.persist()
		return
	match k:
		"new":
			if not g.saved[0].is_empty() and not new_confirm:
				new_confirm = true
				return
			g.restore(g.initial)
			g.save(0)
		"continue","retry":
			g.refresh_slots()
			g.restore(g.saved[0] if g.archive.valid(g.saved[0]) else g.initial)
		"title": g.screen("title")
		"slots","settings","credits":
			g.back = mode
			g.screen(k)
		"bench30","bench1800":
			g.start_bench(30 if k=="bench30" else 1800)
		"raise":
			g.q.raise_pad = 0 if g.q.raise_pad else 68
			g.q.persist()
		"auto":
			g.q.adaptive = not g.q.adaptive
			g.q.reset()
			g.q.persist()
		"sensitivity","touch_scale","opacity":
			var v: float = g.q.get(k)+(.13 if k=="touch_scale" else .15)
			if k=="touch_scale":
				g.q.touch_scale = .86 if v>1.12 else minf(v,1.12)
			else:
				g.q.set(k,.7 if v>(1.01 if k=="opacity" else 1.45) else v)
			g.q.persist()
		"accept":
			if g.story.talk(bag):
				g.save(0)
				g.screen("play")
			else:
				g.notify_info("Libere espaço para receber o ferro")
		"trade": g.screen("trade")
		"ore","root","axe","shield":
			var ok := bag.transact([["sell",bag.first("ore")]]) if k=="ore" else bag.transact([["buy",k]])
			if ok:
				g.save(0)
			g.notify_info("Troca concluída" if ok else "Confira a carga, o saldo e os itens")
		"consume":
			if not g.hero.use_root():
				g.notify_info("Vida cheia")
		"inspect":
			inspecting = not inspecting
			game.inspect(bag.snapshot().items[chosen].code if inspecting else "")
		"filter":
			game.inspect("")
			inspecting = false
			favorites = not favorites
			chosen = ""
			view_scroll = 0
		"more","prev":
			view_scroll += 6 if k=="more" else -6
			game.inspect("")
			inspecting = false
		"equip","unequip","fav","split":
			if not bag.transact([[k,chosen]]):
				g.notify_info("Ação indisponível")
		"merge":
			var s := bag.snapshot()
			for uid: String in s.items:
				if uid!=chosen and s.items[uid].code==s.items[chosen].code and bag.transact([["merge",chosen,uid]]):
					chosen = uid
					return
			g.notify_info("Nenhuma pilha compatível")

func label(x: float,y: float,msg: String,px:=22,c:=WHITE,face:Font=BODY,w:float=-1,center:=false) -> void:
	var at := Vector2(x,y)
	var align := HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	draw_string_outline(face,at,tr(msg),align,w,px,4,Color("07132080"))
	draw_string(face,at,tr(msg),align,w,px,c)

func panel(rect: Rect2,alpha:=.94) -> void:
	draw_rect(rect,Color(.026,.058,.083,alpha))
	draw_rect(rect.grow(-1),Color("c4ad7e66"),false,1.25)
	draw_rect(Rect2(rect.position+Vector2(1,1),Vector2(rect.size.x-2,2)),Color("c8aa6a80"))

func button(k: String,x: float,y: float,w: float,h: float,msg: String,lit:=false,px:=20) -> void:
	var r := Rect2(x,y,w,h)
	var active := lit or r.has_point(hover) or focus_index==zones.size()
	zones[k] = r
	draw_rect(r,Color("b89154") if active else LIGHT)
	draw_rect(r,Color("f0d6a0") if active else Color("8fa1a659"),false,1.0)
	label(x,y+h*.5+px*.32,msg,px,INK if active else WHITE,BODY,w,true)

func diamond(at: Vector2,r: float,c: Color,fill:=false) -> void:
	var p := PackedVector2Array([at+Vector2.UP*r,at+Vector2.RIGHT*r,at+Vector2.DOWN*r,at+Vector2.LEFT*r,at+Vector2.UP*r])
	if fill:
		draw_colored_polygon(p,c)
	else:
		draw_polyline(p,c,2,true)

func bar(x: float,y: float,w: float,h: float,value: float,c: Color) -> void:
	draw_rect(Rect2(x-2,y-2,w+4,h+4),Color("09151cca"))
	draw_rect(Rect2(x,y,w*clampf(value,0,1),h),c)
	draw_line(Vector2(x,y),Vector2(x+w*clampf(value,0,1),y),c.lightened(.35),1.4)

func _draw() -> void:
	zones.clear()
	if not game:
		return
	var g = game
	var w := size.x
	var h := size.y
	var x := w*.5
	var y := h*.5
	var mode: String = g.mode
	if mode not in ["play","title","bench","bag","river"]:
		draw_rect(Rect2(Vector2.ZERO,size),Color("06111a9f"))
	match mode:
		"title":
			draw_texture_rect(grad,Rect2(0,0,w*.64,h),false)
			draw_texture_rect(EMBLEM,Rect2(72,y-262,64,64),false)
			label(154,y-222,"M I D G A R D     /     I",18,GOLD)
			label(66,y-111,"Nordheim",83,WHITE,HEAD)
			label(76,y-67,"O   V O T O   D O   B A R Q U E I R O",17,GOLD)
			var top := y-12
			if g.archive.valid(g.saved[0]):
				button("continue",76,top,332,55,"Continuar",true)
				top += 64
			button("new",76,top,332,55,"Substituir o automático?" if new_confirm else "Novo jogo",top==y-12)
			button("slots",76,top+64,332,55,"Carregar jogo")
			button("settings",76,top+128,332,55,"Configurações")
			button("credits",76,top+192,332,55,"Créditos")
			label(w-290,h-27,"VERSÃO DE DESENVOLVIMENTO    0.4.1",14,MUTED)
		"play": play_hud()
		"river":
			var river = g.valley.river
			var fraction: float = (river.progress - river.START) / (river.end_index - river.START)
			label(40, 62, "Glomma", 36, WHITE, HEAD)
			label(42, 94, ("%.1f / 6.8 km" % (6.778 * fraction)).replace(".", ","), 21, GOLD)
			button("back", w-242, 31, 205, 58, "Voltar ao cais")
			button("previous", x-265, h-96, 150, 58, "− 500 m")
			var caption := "Pausar" if river.moving else "Continuar"
			button("toggle", x-100, h-96, 200, 58, "Rever" if river.progress >= river.end_index else caption, true)
			button("forward", x+115, h-96, 150, 58, "+ 500 m")
		"bag": inventory()
		"settings": settings()
		"pause","dead":
			panel(Rect2(x-238,y-236,476,472))
			label(x-238,y-154,"Pausa" if mode=="pause" else "O rio o levou",38,GOLD,HEAD,476,true)
			if mode=="pause":
				button("back",x-178,y-99,356,61,"Retomar",true)
				button("slots",x-178,y-27,356,61,"Salvar ou carregar")
				button("settings",x-178,y+45,356,61,"Configurações")
			else:
				button("retry",x-178,y-44,356,61,"Tentar novamente",true)
			button("title",x-178,y+122,356,61,"Menu inicial")
		"slots":
			panel(Rect2(x-435,y-256,870,512))
			label(x-390,y-178,"Registros da viagem",36,GOLD,HEAD)
			for i: int in 3:
				var save: Dictionary = g.saved[i]
				var valid: bool = g.archive.valid(save)
				var top := y-130+90*i
				label(x-390,top+22,"Automático" if i==0 else "Registro %d"%i,22,WHITE)
				label(x-390,top+51,save.time+"   ·   Salfrio" if valid else ("Versão incompatível" if save.has("future") else "Vazio"),18,MUTED)
				if valid:
					button("slot"+str(i),x+25,top,168,60,"Carregar")
				if i!=0 and g.back=="pause" and not save.has("future"):
					button("save"+str(i),x+210,top,173,60,"Substituir" if valid else "Salvar")
			button("back",x+185,y+163,200,56,"Voltar")
		"talk","trade","credits","result": dialogue()
		"bench":
			panel(Rect2(25,25,520,108))
			label(48,65,"Travessia   /   "+Quality.NAMES[g.q.index],25,GOLD)
			label(48,103,"%.1f s  /  %d s    ·    %d quadros"%[g.gauge.measured,g.bench_length,g.gauge.times.size()],21)
			button("back",w-217,28,180,61,"Encerrar")
	if g.notice_t>0:
		panel(Rect2(x-228,98,456,54))
		label(x-228,133,g.notice,19,WHITE,BODY,456,true)
	if g.q.adaptive and mode in ["play","bench"]:
		label(34,170,"ADAPTATIVO   %d%%"%g.q.percent(),16,GOLD)

func play_hud() -> void:
	var g = game
	var w := size.x
	var h := size.y
	var x := w*.5
	var hero: Hero = g.hero
	panel(Rect2(26,24,312,81),.79)
	draw_texture_rect(EMBLEM,Rect2(38,36,55,55),false)
	bar(106,49,209,10,hero.hp*.01,Color("c95645"))
	bar(106,72,209,6,hero.stamina*.01,TEAL)
	button("bag",w-273,27,142,60,"Bolsa" if touch else "Bolsa   [I]")
	button("pause",w-118,27,86,60,"II",false,26)
	var distance := hero.position.distance_to(g.goal_pos)
	panel(Rect2(x-231,24,462,64),.72)
	diamond(Vector2(x-199,56),9,GOLD)
	label(x-175,63,g.story.goal(),21,WHITE)
	if g.story.stage!=3:
		label(x+151,63,"%d m"%ceili(distance),19,GOLD)
		var d: Vector3 = g.goal_pos+Vector3.UP*2.45
		if not hero.lens.is_position_behind(d):
			var pos := hero.lens.unproject_position(d)
			if pos.y>115 and distance>2.4:
				diamond(pos,14,INK,true)
				diamond(pos,11,GOLD)
				diamond(pos,4,GOLD,true)
	var enemy: Sentry = g.nearby_foe(10)
	if enemy:
		label(x-180,h-135,("◆   " if hero.locked else "")+("Guardião do Vau" if enemy.boss else "Vigia afogado"),23,WHITE,HEAD,360,true)
		bar(x-172,h-119,344,8,float(enemy.hp)/enemy.max_hp,Color("d76545"))
		if enemy.strike>enemy.length*.47:
			label(x-180,h-79,"PREPARE A GUARDA",18,GOLD,BODY,360,true)
	if g.prompt!="":
		button("use",x-135,h-211,270,60,g.prompt if touch else "[E]    "+g.prompt,true)
	if touch:
		var r: float = 67*g.q.touch_scale
		var c := stick_base if finger>=0 else Vector2(157,h-154-game.q.raise_pad)
		draw_circle(c,r,Color("0b162955"))
		draw_arc(c,r,0,TAU,60,Color("d3c39dbb"),2,true)
		draw_circle(c+stick*r*.67,r*.44,Color("cfdbdb99"))
		for p: Array in [["hit","Golpe",113,130],["heavy","Forte",118,245],["dodge","Esquiva",230,93],["guard","Defesa",255,209],["jump","Salto",368,123],["lock","Alvo",110,360],["heal","Raiz",370,242]]:
			var f: float = clampf(g.q.touch_scale,.86,1.12)
			var pt := Vector2(w-p[2]*f,h-p[3]*f-game.q.raise_pad)
			var radius: float = (51.0 if p[0]=="hit" else 44.0)*f
			var col := Color("12212b")
			col.a = g.q.opacity
			draw_circle(pt,radius,col)
			draw_arc(pt,radius-3,0,TAU,60,GOLD if p[0]=="hit" else MUTED,1.35,true)
			label(pt.x-radius,pt.y+6,p[1],int(18*f),WHITE,BODY,radius*2,true)
			zones[p[0]] = Rect2(pt-Vector2.ONE*radius,Vector2.ONE*radius*2)
	else:
		panel(Rect2(x-552,h-63,1104,44),.8)
		label(x-552,h-34,"WASD  Mover    /    Mouse central  Câmera    /    F  Golpe    /    R  Forte    /    G  Guarda    /    Q  Esquiva    /    Tab  Alvo    /    H  Raiz",18,MUTED,BODY,1104,true)

func inventory() -> void:
	var hero: Hero = game.hero
	var s := hero.bag.snapshot()
	var x := size.x-821
	var y := size.y*.5
	panel(Rect2(x,y-330,790,660))
	label(x+35,y-258,"Bolsa",42,GOLD,HEAD)
	button("filter",x+405,y-307,187,55,"Favoritos" if not favorites else "Ver tudo",favorites)
	button("back",x+610,y-307,147,55,"Voltar")
	label(x+36,y-201,"%.2f / 24 kg        •        %d moedas        •        Ataque %d        •        Defesa %d"%[hero.bag.weight(s)/1000.0,s.coins,hero.stats.x,hero.stats.y],21,MUTED)
	draw_line(Vector2(x+35,y-176),Vector2(x+751,y-176),Color("967748"),1)
	var ids: Array = s.items.keys().filter(func(uid:String)->bool: return not favorites or s.items[uid].fav)
	if view_scroll >= ids.size():
		view_scroll = 0
	if ids.is_empty():
		label(x+35,y-103,"Nenhum item aqui.",22,MUTED)
		return
	if chosen not in ids.slice(view_scroll,view_scroll+6):
		chosen = ids[view_scroll]
	for i: int in range(view_scroll,mini(view_scroll+6,ids.size())):
		var key: String = ids[i]
		var row: Dictionary = s.items[key]
		var spec: ItemSpec = Bag.CATALOG[row.code]
		var flag := "★  " if row.fav else ""
		if key in s.slots.values():
			flag += "◆  "
		button("row"+key,x+34,y-152+63*(i-view_scroll),335,56,flag+spec.title+"    ×"+str(row.qty),chosen==key,19)
	if view_scroll>0:
		button("prev",x+34,y+242,152,54,"Anterior")
	if ids.size()>view_scroll+6:
		button("more",x+209,y+242,160,54,"Próxima")
	var item: Dictionary = s.items[chosen]
	var def: ItemSpec = Bag.CATALOG[item.code]
	var left := x+405
	label(left,y-118,def.title,24,WHITE,HEAD)
	label(left,y-81,RANK[def.rarity]+"     /     "+def.category,19,GOLD)
	draw_multiline_string(BODY,Vector2(left,y-31),tr(def.story),HORIZONTAL_ALIGNMENT_LEFT,338,20,4,MUTED)
	var detail := "%.2f kg   •   %d moedas"%[def.grams*.001,def.price]
	if def.slot!="":
		detail += "   •   +"+str(def.attack if def.attack else def.defense)+(" ATQ" if def.attack else " DEF")
	label(left,y+76,detail,19)
	if def.model:
		button("inspect",left,y+171,347,54,"Ver personagem" if inspecting else "Inspecionar em 3D")
	if def.slot!="":
		var on: bool = chosen in s.slots.values()
		button("unequip" if on else "equip",left,y+103,347,56,"Desequipar" if on else "Equipar",true)
	elif def.healing>0:
		button("consume",left,y+103,347,56,"Consumir",true)
	if item.qty>1:
		button("split",left,y+171,165,54,"Separar 1")
	if s.items.values().filter(func(it:Dictionary)->bool:return it.code==item.code).size()>1 and def.max_stack>1:
		button("merge",left+179,y+171,168,54,"Juntar")
	button("fav",left,y+239,347,54,"Remover dos favoritos" if item.fav else "Favoritar")
	label(0,y+295,"Arraste para girar",19,MUTED,BODY,x,true)

func settings() -> void:
	var q: Quality = game.q
	var x := size.x*.5-563
	var y := size.y*.5-332
	panel(Rect2(x,y,1126,664))
	label(x+36,y+61,"Configurações",35,GOLD,HEAD)
	button("back",x+927,y+20,166,57,"Voltar")
	for i: int in 6:
		button("profile"+str(i),x+34+i*177,y+101,167,58,Quality.NAMES[i],q.index==i,18)
	for i: int in Quality.KEYS.size():
		var value := str(q.get_value(i))+("%" if i in [0,4] else "")
		button("set"+str(i),x+34+(i%3)*355,y+184+floori(i/3.0)*64,344,54,Quality.KEYS[i]+"    ·    "+value,false,19)
	var auto := "Adaptação ativa" if q.adaptive else "Escala fixa"
	button("auto",x+34,y+454,252,57,auto,q.adaptive)
	button("sensitivity",x+300,y+454,252,57,"Câmera   %.2f×"%q.sensitivity)
	button("touch_scale",x+566,y+454,252,57,"Toque   %.2f×"%q.touch_scale)
	button("opacity",x+832,y+454,252,57,"Opacidade   %d%%"%roundi(q.opacity*100))
	button("raise",x+34,y+551,352,62,"Controles   ·   "+("altos" if q.raise_pad else "baixos"))
	button("bench30",x+405,y+551,317,62,"Percurso de 30 segundos")
	button("bench1800",x+742,y+551,350,62,"Sessão de 30 minutos")

func dialogue() -> void:
	var x := size.x*.5
	var y := size.y*.5
	var g = game
	panel(Rect2(x-435,y-233,870,466))
	var title := ""
	var msg := ""
	match g.mode:
		"talk":
			title = "Yrsa  /  Barqueira"
			msg = g.story.DIALOG[g.story.stage]
			button("accept",x-387,y+118,278,65,["Aceitar o pedido","Seguir viagem","Entregar a pedra","Seguir viagem"][g.story.stage],true)
			button("trade",x-90,y+118,232,65,"Negociar")
		"trade":
			title = "O balcão de Yrsa"
			msg = "Saldo de %d moedas. A barqueira aceita ferro do leito em troca de prata."%g.hero.bag.snapshot().coins
			button("root",x-387,y-26,366,59,"Raiz de inverno   ·   4")
			button("ore",x+1,y-26,385,59,"Vender ferro   ·   +3")
			button("axe",x-387,y+45,366,59,"Machado do vau   ·   24")
			button("shield",x+1,y+45,385,59,"Escudo   ·   19")
		"credits":
			title = "Nordheim"
			msg = "O voto do barqueiro   /   Versão de desenvolvimento 0.4.1\n\nMotor Godot 4.7.2, licença MIT. Modelagem em Blender. Materiais e céu do Poly Haven, CC0. Fontes Cinzel e Lato, SIL OFL. Glomma © Kartverket e NVE. Consulte NOTICE no projeto."
		"result":
			title = "Travessia   /   Medição"
			var r: Dictionary = g.gauge.report(g.q,get_viewport().size)
			msg = "Aquecimento incompleto. Nenhum quadro medido." if r.is_empty() else "%s   ·   %s\n%d quadros em %.1f s   ·   %.1f FPS\nMediana %.1f ms    /    p95 %.1f ms    /    p99 %.1f ms\nPico de %d chamadas de desenho por quadro."%[r.renderer,r.profile,r.samples,r.measured_s,r.fps,r.p50_ms,r.p95_ms,r.p99_ms,r.max_draws]
	label(x-385,y-144,title,35,GOLD,HEAD)
	draw_multiline_string(BODY,Vector2(x-385,y-78),tr(msg),HORIZONTAL_ALIGNMENT_LEFT,770,23,6,WHITE)
	button("back",x+164,y+118,222,65,"Voltar")
