extends SceneTree
# Testa toques, movimento livre e combate contra a IA em tempo de simulação.
var g
var failures=0
func _initialize():call_deferred("run")
func expect(value,label):
    if not value:failures+=1
    print("PASS " if value else "FAIL ",label)
func press(key):
    g.controls.send(key,true)
    g.controls.send(key,false)
func step():
    await physics_frame
    if g.mode=="play":g.advance(1.0/60)
func run():
    g=load("res://scenes/requiem.tscn").instantiate()
    root.add_child(g)
    current_scene=g
    g.is_test=true
    g.record.options.touch=true
    g.record.options.detail=0
    g.begin_session(96,0,[0,2,1,1,2])
    g.open("play")
    var p=g.hero
    var down=InputEventScreenTouch.new()
    down.position=Vector2(120,502)
    down.index=4
    down.pressed=true
    g._input(down)
    var swipe=InputEventScreenDrag.new()
    swipe.index=4
    swipe.position=Vector2(120,436)
    g._input(swipe)
    await process_frame
    await process_frame
    var jump=InputEventScreenTouch.new()
    jump.position=g.controls.actions.jump[0]
    jump.index=5
    jump.pressed=true
    for i in 45:
        if i==7:g._input(jump)
        await step()
    print("TOUCH ",p.position," ",p.action," stick ",g.controls.stick)
    expect(p.position.z<20 and p.position.y>.06,"toque simultâneo para mover e saltar")
    down.pressed=false
    jump.pressed=false
    g._input(down)
    g._input(jump)
    expect(g.controls.stick.is_zero_approx() and not g.controls.down("jump"),"soltar as duas ações")
    var pad=InputEventJoypadButton.new()
    pad.button_index=JOY_BUTTON_X
    pad.pressed=true
    g._input(pad)
    expect(g.controls.tap("hit"),"ataque pelo controle")
    pad.pressed=false
    g._input(pad)
    g.controls.reset()
    g.controls.stick=Vector2.UP*.82
    var foe=g.enemies[0]
    var initial=p.hp
    for i in 600:
        if p.position.z<12.3:g.controls.stick=Vector2.ZERO
        if p.position.distance_to(foe.position)<2.04:g.controls.send("hit",true)
        await step()
        if foe.hp<=0 or g.mode!="play":break
    expect(foe.hp<=0 and p.hp>0,"combate normal contra o primeiro inimigo")
    print("HITS ",p.impacts," HP ",p.hp," / ",initial," pos ",p.position)
    g.controls.reset()
    for i in 6:
        g.switch_zone(i)
        p=g.hero
        await physics_frame
        await physics_frame
        p.position=g.level.goal+Vector3(0,.07,1.15)
        press("use")
        await step()
        expect(i in g.d.relic,"interação com selo na região "+str(i))
        g.camera.yaw=0
        p.position=Vector3(0,.05,-9.45)
        g.camera.align(p)
        g.controls.stick=Vector2.UP
        for frame in 185:
            await step()
            if g.mode!="play":break
        expect(g.mode=="encounter","passagem física até a arena "+str(i))
        if g.mode!="encounter":break
        g.open("play")
        var f=g.boss
        var before=f.hp
        var lowest=p.hp
        var defended=0
        var elapsed=0
        for frame in 2280:
            elapsed+=1
            var dist=p.position.distance_to(f.position)
            g.controls.stick=Vector2.UP*.85 if dist>2.19 else Vector2.ZERO
            if f.rite>0:
                g.controls.stick=Vector2.DOWN if dist<6.18 else Vector2.ZERO
                if f.crown==3 and f.rite<.36 and p.is_on_floor():press("jump")
            elif f.state=="windup" and f.window<.155 and dist<4.7 and not p.busy():
                if f.pattern==3:press("roll")
                else:
                    g.controls.send("guard",true)
                    defended+=1
            elif f.state!="windup" or f.window>.3:
                g.controls.send("guard",false)
                if not p.busy():
                    if p.hp<58 and g.d.flask>0:press("drink")
                    elif p.cooldown<=0 and g.d.mp>17 and dist>2.35 and (i>0 or frame<120):press("cast")
                    elif dist<2.54 and p.stamina>18:press("hit")
            await step()
            lowest=minf(lowest,p.hp)
            if g.mode!="play":break
        print("DUEL ",i," frames ",elapsed," boss ",f.hp," / ",before," player ",p.hp," min ",lowest," hits ",p.impacts," parry inputs ",defended," state ",g.mode)
        expect(f.hp<before and f.phase==2 and p.impacts>1,"combate e mudança de fase no encontro "+str(i))
        expect(g.mode=="victory","vitória com entradas normais na arena "+str(i))
        if g.mode!="victory":continue
        g.open("play")
        g.controls.reset()
        g.camera.yaw=0
        p.position=Vector3(0,.05,-27.65)
        p.velocity=Vector3.ZERO
        g.camera.align(p)
        g.controls.stick=Vector2.UP*.78
        for j in 138:
            await step()
            if p.position.z< -31.96:break
        expect(p.position.y>.53 and g.nearest=="exit","subida ao altar "+str(i)+" "+str(p.position))
        g.controls.reset()
    print("FAILURES ",failures)
    g.audio.shutdown()
    var end=Time.get_ticks_msec()+500
    while Time.get_ticks_msec()<end:await process_frame
    quit(failures)
