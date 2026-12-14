extends SceneTree
var g
var savedir
func _initialize():call_deferred("run")
func shot(label):
    await process_frame
    await RenderingServer.frame_post_draw
    print("SHOT ",label," draw=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," tris=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
    root.get_texture().get_image().save_png(savedir+"/"+label+".png")
func run():
    savedir=OS.get_environment("W")
    g=load("res://scenes/requiem.tscn").instantiate()
    root.add_child(g)
    current_scene=g
    g.is_test=true
    g.record.slot=95
    g.record.options.detail=1
    g.record.options.touch=true
    g.level.apply_quality()
    if not "--zones" in OS.get_cmdline_user_args():
        await shot("title")
        g.menus.create()
        g.menus.change_look(1)
        await shot("create")
        g.begin_session(95,0,[0,2,0,0,0])
        await shot("intro")
        g.open("play")
        g.advance(.02)
        await shot("journey")
        g.open("map")
        await shot("map")
        g.open("bag")
        await shot("bag")
        g.open("play")
        g.hero.position=Vector3(0,0,11)
        g.camera.align(g.hero)
        g.camera.update(g,.05)
        g.banner_time=0
        g.enemies[0].position=Vector3(.15,0,8.67)
        g.locked=g.enemies[0]
        g.locked.prepare(2.33)
        g.hero.attack(false,0)
        g.hero.mixer.seek(.31,true)
        await shot("duel")
    for i in (range(1,6) if "--zones" in OS.get_cmdline_user_args() else [0]):
        g.switch_zone(i)
        g.d.relic.append(i)
        g.level.refresh()
        g.hero.position=Vector3(0,0,-18)
        g.camera.align(g.hero)
        g.camera.update(g,.05)
        g.banner_time=0
        g.level.tick(.03,g.hero.position)
        g.boss=g.enemies.back()
        g.boss.awake=true
        g.boss.position=Vector3(0,.05,-23)
        g.locked=g.boss
        await shot("zone"+str(i))
    g.audio.shutdown()
    await create_timer(.35,true,false,true).timeout
    g.queue_free()
    await create_timer(.45,true,false,true).timeout
    quit()
