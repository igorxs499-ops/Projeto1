extends Node
# Regressão integrada. Use um diretório de dados isolado, como em tools/build.sh.
var passed=0
var failures=[]
var g
func check(cond,desc):
    if cond:
        print("PASS ",desc)
        passed+=1
    else:
        failures.append(desc)
        print("FAIL ",desc)
func at_point(k):
    g.hero.position=g.level.points[k]+Vector3(0,.05,.94)
    g.camera.align(g.hero)
    g.interact()
    g.hero.action=""
func run(game):
    g=game
    seed(355)
    g.record.options.touch=true
    g.record.options.detail=0
    g.menus.choose_slots(true)
    g.menus.select_slot(94)
    g.menus.create()
    g.menus.change_look(0)
    g.menus.change_job(1)
    check(g.hero.nodes.Vesper.visible and g.hero.nodes.Helm.visible,"prévia de classe e elmo")
    g.begin_session(94,0,[0,2,0,0,0])
    check(g.mode=="prologue","prólogo")
    g.open("play")
    await get_tree().physics_frame
    await get_tree().physics_frame
    var p=g.hero
    check(p.mixer.get_animation_list().size()>=24 and p.tree.active,"rig e locomoção")
    var origin=p.position
    g.controls.stick=Vector2.UP*.78
    for n in 35:
        await get_tree().physics_frame
        g.advance(1.0/60)
    g.controls.stick=Vector2.ZERO
    check(p.position.z<origin.z-1.1 and p.is_on_floor(),"deslocamento e colisão com piso")
    var foe=g.enemies[0]
    p.position=Vector3(0,.05,17)
    foe.position=Vector3(0,.05,15.35)
    p.velocity=Vector3.ZERO
    p.rotation.y=PI
    var initial=foe.hp
    p.attack(false,0)
    for n in 12:p.tick(1.0/60)
    check(foe.hp==initial,"sem dano antes do contato")
    for n in 16:p.tick(1.0/60)
    check(foe.hp<initial and p.impacts==1,"um impacto por janela")
    p.action=""
    p.guard=.11
    p.immune=0
    var hp=p.hp
    p.receive(foe,50,30)
    check(p.hp==hp and p.counter>0 and foe.stagger>0,"aparo e interrupção")
    p.guard=0
    g.controls.taps.roll=true
    p.tick(.015)
    g.controls.clear()
    p.receive(foe,38,12)
    check(p.hp==hp and p.immune>0,"invulnerabilidade da esquiva")
    p.action=""
    p.immune=0
    p.receive(foe,35,14)
    check(p.hp<hp,"dano fora da esquiva")
    p.stagger=0
    p.drink()
    for n in 62:p.tick(1.0/60)
    check(p.hp==hp and g.d.flask==3,"uso de elixir")
    foe.position=Vector3(8,.06,-15)
    p.position=Vector3(8,.06,-9)
    await get_tree().physics_frame
    check(not foe.sight(p.position),"visão bloqueada por muralha")
    p.position=Vector3(0,.05,20)
    foe.position=Vector3(0,.05,15)
    p.rotation.y=PI
    p.velocity=Vector3.ZERO
    for s in 8:
        g.d.mp=g.record.max_mp()
        g.d.spell=s
        p.cooldown=0
        p.action=""
        p.cast()
        for n in 54:
            p.tick(1.0/60)
            g.effects.tick(1.0/60)
        check(g.d.mp<g.record.max_mp() and p.released,"magia "+g.C.SPELLS[s][0])
    check(p.shield>0 and foe.hp<=0,"projétil, morte e proteção")
    g.d.spell=0
    g.open("play")
    for i in 6:
        await get_tree().physics_frame
        await get_tree().physics_frame
        check(g.d.zone==i and g.mode=="play","entrada "+str(i))
        var map=get_viewport().world_3d.navigation_map
        await get_tree().physics_frame
        await get_tree().physics_frame
        var path=NavigationServer3D.map_get_path(map,Vector3(0,0,20),g.level.points.relic,true)
        check(path.size()>1 and path[path.size()-1].distance_to(g.level.goal)<2.5,"caminho até o selo "+str(i))
        var gate_hit=PhysicsRayQueryParameters3D.create(Vector3(0,1,-10),Vector3(0,1,-14),1)
        check(not g.level.get_world_3d().direct_space_state.intersect_ray(gate_hit).is_empty(),"grades fechadas "+str(i))
        for k in ["npc","page","ashes","npc"]:
            at_point(k)
            if k=="npc" and i in g.d.ashes:g.decide(i%2==0)
            g.open("play")
        check(i in g.d.talk and i in g.d.page and i in g.d.side,"diálogo, inscrição e escolha "+str(i))
        at_point("herb0")
        at_point("chest")
        at_point("relic")
        await get_tree().physics_frame
        await get_tree().physics_frame
        check(g.level.get_world_3d().direct_space_state.intersect_ray(gate_hit).is_empty(),"grades abertas "+str(i))
        check(i in g.d.chest and i in g.d.relic and g.d.bloom>0,"saque e missão "+str(i))
        if i==0:
            g.open("bag")
            g.menus.upgrade("craft",0)
            g.menus.upgrade("forge",0)
            g.menus.upgrade("rune",0)
            check(g.d.bloom==0 and g.d.forge[0]==1 and g.d.rune[0]==0,"alquimia, forja e encanto")
            g.open("trade")
            g.menus.upgrade("equip",1)
            check(1 in g.d.owned and p.nodes.Vesper.visible,"compra e equipamento")
            g.open("stats")
            var pts=g.d.points
            g.menus.upgrade("stat",0)
            g.open("tree")
            g.menus.upgrade("skill",0)
            check(g.d.points==pts-1 and 0 in g.d.skill,"experiência, atributos e talento")
            for k in ["book","map","settings","help","pause","spells"]:g.open(k)
            g.open("play")
        g.hero.position=Vector3(0,.05,-15)
        g.camera.align(g.hero)
        g.advance(.016)
        check(g.mode=="encounter" and g.boss!=null,"introdução "+str(i))
        if g.boss==null:break
        g.open("play")
        var f=g.boss
        f.prepare(2)
        check(f.window>0 and f.state=="windup","antecipação "+str(i))
        f.hurt(f.health*.57,0)
        f.tick(.016)
        check(f.phase==2,"segunda fase "+str(i))
        check(f.rite>0 and is_instance_valid(f.field),"ritual anunciado "+str(i))
        f.tick(2.42)
        f.hurt(f.health*2,30)
        check(g.mode=="victory" and i in g.d.boss,"vitória "+str(i))
        g.open("play")
        at_point("exit")
    for i in 3:
        g.ending(i)
        check(g.mode=="ending" and g.d.end==i,"final "+str(i))
    g.open("play")
    g.save_game()
    var expected=g.d.level
    g.resume_slot(94)
    check(g.d.level==expected and g.d.boss.size()==6 and g.d.end==2 and g.d.grace==3,"recarregar campanha")
    var file=FileAccess.open("user://vigilia94.json",FileAccess.WRITE)
    file.store_string("arquivo truncado")
    file.close()
    check(g.record.peek(94).get("end")==2,"restaurar backup após corrupção")
    g.hero.hp=1
    g.hero.receive(g.enemies[0],99,20)
    check(g.mode=="death","tela de morte")
    g.revive()
    check(g.hero.hp==g.record.max_hp() and g.d.boss.size()==6 and g.mode=="play","renascer com progresso")
    print("RESULT ",passed," PASS / ",failures.size()," FAIL ",failures)
    g.audio.shutdown()
    await get_tree().create_timer(.32).timeout
    await get_tree().create_timer(.32,true,false,true).timeout
    get_tree().quit(failures.size())
