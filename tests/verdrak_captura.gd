extends SceneTree
var g
var dragon
var capture_dir
func _initialize() -> void:call_deferred("run")

func snap(name: String):
    await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(capture_dir+"/"+name+".png")

func run() -> void:
    capture_dir=OS.get_environment("CAPTURE_DIR")
    g=load("res://scenes/requiem.tscn").instantiate()
    root.add_child(g)
    current_scene=g
    g.is_test=true
    g.record.options.detail=1
    g.record.options.scale=1.0
    g.begin_session(97,0,[0,2,0,0,0])
    g.switch_zone(5)
    g.hero.position=Vector3(0,.04,-16.3)
    g.d.relic.append(5)
    g.level.refresh()
    await physics_frame
    await physics_frame
    g.advance(.016)
    g.open("play")
    dragon=g.boss
    g.banner_time=0
    g.fought=true
    g.hero.rotation.y=PI
    g.camera.align(g.hero)
    g.camera.update(g,.086)
    await snap("verdrak-abismo")
    dragon.animate("Invoke",0.0,0,true)
    dragon.mixer.seek(.95,true)
    dragon.update_pose(true)
    dragon.state="recover"
    g.effects.breath(dragon,Vector3(-2.61,-.04,-14.45),24)
    await snap("verdrak-sopro")
    var camera:=Camera3D.new()
    g.add_child(camera)
    camera.position=Vector3(-7,3,-18.7)
    camera.look_at(dragon.position+Vector3.UP*.83)
    camera.fov=61
    camera.current=true
    dragon.die()
    dragon.mixer.seek(2.54,true)
    dragon.update_pose(true)
    g.hud.hide()
    await snap("verdrak-morte")
    g.audio.shutdown()
    await create_timer(.52).timeout
    quit()
