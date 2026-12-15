extends Node3D
const C=preload("res://resources/chronicle.gd")
const Record=preload("res://scripts/rpg/record.gd")
const District=preload("res://scripts/world/district.gd")
const Body=preload("res://scripts/combat/body.gd")
const Pilgrim=preload("res://scripts/player/pilgrim.gd")
const Dragon=preload("res://scripts/ai/verdrak.gd")
const Enemy=preload("res://scripts/ai/sentinel.gd")
const Effects=preload("res://scripts/combat/miracles.gd")
var record=Record.new()
var controls=preload("res://scripts/player/commands.gd").new()
var audio=preload("res://scripts/world/score.gd").new()
var camera=preload("res://scripts/player/camera.gd").new()
var hud=preload("res://scripts/ui/hud.gd").new()
var menus=preload("res://scripts/ui/menus.gd").new()
var level
var sky_resource=Sky.new()
var hero
var witness
var effects
var enemies=[]
var d
var locked
var boss
var scene
var mode="title"
var nearest=""
var nearby=false
var fought=false
var notice=""
var note_time=0.0
var banner=""
var banner_time=0.0
var timer=0.0
var save_timer=0.0
var menu_time=0.0
var safe=false
var intro=false
var last_damage=0.0
var loading=false
var is_test=false
const PROMPT={"rest":"Santuário","npc":"Conversar","page":"Ler inscrição","gate":"Examinar portão","relic":"Tomar selo","chest":"Abrir baú","ashes":"Recolher cinzas","exit":"Tocar o altar"}
func _ready():
    get_tree().auto_accept_quit=false
    add_child(camera)
    camera.current=true
    add_child(audio)
    audio.setup(record.options)
    var ui=CanvasLayer.new()
    add_child(ui)
    ui.add_child(hud)
    hud.setup(self)
    ui.add_child(menus)
    menus.setup(self)
    record.start(0,0,[0,2,0,0,0])
    d=record.d
    assemble(true)
    open("title")
    if "--check-startup" in OS.get_cmdline_user_args():
        is_test=true
        call_deferred("check_startup")
    if "--qa" in OS.get_cmdline_user_args() and OS.has_feature("editor"):
        is_test=true
        call_deferred("qa")
func check_startup():
    # Verificação opcional do binário instalado. Não abre nem modifica um slot.
    await get_tree().process_frame
    print("ASHEN title ",mode," animation clips ",hero.mixer.get_animation_list().size())
    assemble(false)
    open("play")
    await get_tree().physics_frame
    await get_tree().physics_frame
    advance(1.0/60)
    await get_tree().process_frame
    print("ASHEN play ",mode," actors ",enemies.size()," renderer ",RenderingServer.get_current_rendering_method())
    var ok=enemies.size()==5 and hero.mixer.has_animation("Vigil") and mode=="play"
    mode="exit"
    audio.shutdown()
    scene.queue_free()
    await get_tree().create_timer(.46).timeout
    get_tree().quit(0 if ok else 1)
func qa():
    var suite=load("res://tests/campaign.gd").new()
    add_child(suite)
    suite.run(self)
func assemble(preview=false):
    locked=null
    boss=null
    if scene:
        remove_child(scene)
        scene.queue_free()
    enemies.clear()
    scene=Node3D.new()
    add_child(scene)
    level=District.new()
    scene.add_child(level)
    level.make(record,sky_resource)
    effects=Effects.new()
    effects.g=self
    scene.add_child(effects)
    hero=Pilgrim.new()
    scene.add_child(hero)
    hero.setup(self)
    hero.position=Vector3(d.pos[0],maxf(.04,d.pos[1]),d.pos[2])
    camera.align(hero)
    camera.yaw=d.yaw
    camera.pitch=-.165
    camera.boom=4.07
    camera.shake=0
    controls.reset()
    nearest=""
    timer=0
    save_timer=0
    note_time=0
    banner_time=0
    fought=false
    var cfg=C.ZONES[d.zone]
    if preview:
        hero.position=Vector3(1.91,0,18.98)
        hero.rotation.y=-.64
        camera.fov=45
        audio.song(6)
        update_title(0)
        return
    witness=Body.new()
    scene.add_child(witness)
    witness.construct([d.zone%2,d.zone%2,d.zone%3,2,(d.zone+1)%3],-1,8)
    witness.position=level.npc_at
    for i in cfg.foes.size():
        var p=cfg.foes[i]
        if str(d.zone)+"/"+str(i) not in d.dead:spawn(i,Vector3(p[0],.06,p[1]))
    if d.zone not in d.boss:spawn(99,Vector3(0,.06,-25),true)
    audio.song(d.zone)
    banner=cfg.name
    banner_time=4.2
    camera.update(self,.05)
    level.tick(0,hero.position)
func spawn(id,p,chief=false):
    var e=Dragon.new() if chief and d.zone==5 else Enemy.new()
    scene.add_child(e)
    e.setup(self,id,p,chief)
    enemies.append(e)
func update_title(dt):
    menu_time+=dt
    var create=mode=="create"
    var dist=2.88 if create else 3.39
    camera.position=hero.position+Vector3(-.25+sin(menu_time*.21)*.26,1.4 if create else 1.45,dist)
    camera.look_at(hero.position+Vector3(-1.21 if create else -1.03,1.02,0))
    level.tick(dt,hero.position)
func preview_look(look,job):
    hero.art.free()
    hero.box.free()
    hero.nodes.clear()
    hero.construct(look,job)
func begin_session(index,job,look):
    record.start(index,job,look)
    d=record.d
    intro=true
    switch_zone(0,false)
func resume_slot(index):
    var saved=record.peek(index)
    if saved.is_empty():return
    record.slot=index
    record.d=saved
    d=record.d
    intro=false
    switch_zone(d.zone,false)
func switch_zone(index,relocate=true):
    if loading:return
    loading=true
    if relocate:
        d.zone=index
        if index not in d.seen:d.seen.append(index)
        d.pos=[0,.09,22]
        d.yaw=0.0
        d.hp=record.max_hp()
        d.mp=record.max_mp()
    open("loading")
    if not is_test:
        await get_tree().process_frame
        await get_tree().process_frame
    assemble()
    loading=false
    if intro:
        intro=false
        open("prologue")
    else:open("play")
    save_game()
func title():
    if mode!="death":save_game()
    record.start(0,0,[0,2,0,0,0])
    d=record.d
    assemble(true)
    open("title")
func open(key):
    mode=key
    controls.reset()
    if not OS.has_feature("mobile"):
        Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if key=="play" and not record.options.touch and not is_test else Input.MOUSE_MODE_VISIBLE
    hud.visible=key=="play"
    menus.show_page(key)
    if hero and is_instance_valid(hero) and hero.art:
        hero.art.process_mode=Node.PROCESS_MODE_INHERIT if key in ["play","title","create","slots","death"] else Node.PROCESS_MODE_DISABLED
        for f in enemies:
            f.art.process_mode=Node.PROCESS_MODE_INHERIT if key in ["play","death"] or (key=="victory" and f.has_method("mouth")) else Node.PROCESS_MODE_DISABLED
func save_game():
    if not is_instance_valid(hero) or hero.hp<=0 or mode in ["title","slots","create"]:return false
    var p=hero.position
    d.pos=[p.x,maxf(p.y,.05),p.z]
    d.yaw=camera.yaw
    d.hp=hero.hp
    var ok=record.save()
    if not ok:note("Falha ao gravar neste dispositivo")
    save_timer=0
    return ok
func note(s):
    notice=s
    note_time=2.9
func _input(e):
    if mode=="play":controls.event(e,record.options.touch)
    elif e.is_action_pressed("ui_cancel") and not e.is_echo():menus.back()
func _notification(what):
    if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:
        if mode=="play" and not is_test:
            save_game()
            open("pause")
    if what==NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
        if mode=="play":open("pause")
        else:menus.back()
    if what==NOTIFICATION_WM_CLOSE_REQUEST:quit_game()
func quit_game():
    if mode=="play":save_game()
    mode="exit"
    audio.shutdown()
    await get_tree().create_timer(.27).timeout
    get_tree().quit()
func _process(dt):
    if not is_node_ready():return
    if mode in ["title","create","slots"] or mode=="settings" and menus.origin=="title":update_title(dt)
    audio.update(dt,fought)
    if mode=="play":hud.queue_redraw()
    if mode!="play":menus.queue_redraw()
func _physics_process(dt):
    if mode!="play" or is_test:return
    advance(dt)
func advance(dt):
    timer+=dt
    d.time+=dt
    note_time-=dt
    banner_time-=dt
    save_timer+=dt
    controls.update(dt)
    for key in ["pause","bag","map","book"]:
        if controls.tap(key):
            open(key)
            return
    camera.update(self,dt)
    proximity()
    hero.tick(dt)
    controls.clear()
    if mode!="play":return
    fought=false
    for foe in enemies:
        foe.tick(dt)
        if foe.hp>0 and (foe.memory>0 or foe.state=="windup"):fought=true
        if mode!="play":return
    effects.tick(dt)
    level.tick(dt,hero.position)
    if hero.position.y < -6:
        hero.position=Vector3(0,.1,22)
        camera.align(hero)
    if hero.position.distance_to(witness.position)<4:
        witness.face(hero.position-witness.position,minf(dt*4,1))
        witness.animate("Vigil")
    else:
        var target=level.npc_at+Vector3(.64*sin(timer*.58),0,.45*cos(timer*.58))
        witness.face(target-witness.position,dt*4)
        witness.position=witness.position.move_toward(target,.4*dt)
        witness.animate("Walk",0,.55)
        level.points.npc=witness.position
    if save_timer>32 and not fought:save_game()
func proximity():
    nearest=""
    var best=2.75
    for key in level.points:
        var dist=hero.position.distance_to(level.points[key])
        if dist<best:
            nearest=key
            best=dist
func interact():
    proximity()
    if nearest=="":
        note("Aproxime-se de uma pessoa ou objeto")
        return
    var i=d.zone
    var cfg=C.ZONES[i]
    var key=nearest
    match key:
        "npc":
            if i not in d.talk:d.talk.append(i)
            witness.animate("Speak",1.3,0,true)
            open("npc")
        "rest":
            hero.hp=record.max_hp()
            hero.stamina=record.max_sp()
            d.mp=record.max_mp()
            d.flask=maxi(3,d.flask)
            audio.play("peal9")
            open("rest")
        "page":
            if i not in d.page:
                d.page.append(i)
                reward(22,4)
            open("page")
        "gate":note("O portão exige "+cfg.key)
        "exit":
            if i not in d.boss:note("O guardião conserva o fragmento")
            elif i==5:open("choice")
            else:
                switch_zone(i+1)
                return
        "relic","ashes","chest","herb0","herb1","herb2":
            hero.begin("use","Reach",.64)
            level.collect(key)
            audio.play("peal8",hero.position)
            if key=="relic":
                d.relic.append(i)
                level.refresh()
                audio.play("gate",Vector3(0,0,-12))
                reward(36,12)
                note(cfg.key+"  ·  portão aberto")
            elif key=="ashes":
                d.ashes.append(i)
                note("Cinzas sem nome  ·  fale com "+cfg.npc.get_slice(",",0))
            elif key=="chest":
                d.chest.append(i)
                d.ore+=3
                d.flask+=2
                reward(33,30)
                note("Baú  ·  3 minérios, 2 elixires e 30 óbolos")
            else:
                d.herbs.append(str(i)+key)
                d.bloom+=1
                note("Flor de cinza  ·  ingrediente de elixir")
    nearest=""
    save_game()
func decide(returned):
    d.side.append(d.zone)
    d.ashes.erase(d.zone)
    if returned:
        d.grace+=1
        if not d.has("given"):d.given=[]
        d.given.append(d.zone)
        d.flask+=2
    else:
        d.guard+=1
        d.ore+=2
    reward(50,12 if returned else 44)
    save_game()
    open("npc")
func encounter(foe):
    boss=foe
    audio.song(d.zone,true)
    audio.play("growl",boss.position)
    locked=boss
    open("encounter")
func reward(xp,coin):
    d.coin+=coin
    if record.gain(xp):
        hero.hp=record.max_hp()
        hero.stamina=record.max_sp()
        banner="Nível "+str(d.level)+"   ·   +2 atributos"
        banner_time=3
func victory(foe):
    if locked==foe:locked=null
    if foe.boss:
        d.boss.append(d.zone)
        boss=null
        reward(154+d.zone*20,85)
        d.ore+=3
        hero.hp=record.max_hp()
        d.mp=record.max_mp()
        audio.song(d.zone)
        audio.play("peal9")
        save_game()
        open("victory")
        if foe.has_method("mouth") and not is_test:
            menus.hide()
            await foe.mixer.animation_finished
            if mode=="victory" and is_instance_valid(foe):
                menus.show()
    else:
        d.dead.append(foe.tag)
        d.ore+=1
        reward(42+d.zone*5,13+d.zone*2)
        note("+%d experiência   ·   +1 minério"%[42+d.zone*5])
func lose():
    audio.play("growl")
    open("death")
func revive():
    d.coin=maxi(0,d.coin-5)
    d.flask=maxi(3,d.flask)
    switch_zone(d.zone)
func ending(i):
    if i==2 and d.grace<3:return
    d.end=i
    save_game()
    open("ending")
func arc(p,yaw,radius,color):effects.sweep(p,yaw,radius,color,false)
func wave(p,radius,color):effects.sweep(p,0,radius,color,true)
func spark(p,color):effects.spark(p,color)
func bolt(p,dir,el,value,enemy,source=null):effects.launch(p,dir,el,value,enemy,source)
