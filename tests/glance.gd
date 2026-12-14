extends SceneTree
func _initialize():call_deferred("go")
func go():
    var save=preload("res://scripts/rpg/record.gd").new()
    save.start(0,0,[0,2,1,0,1])
    var scene=preload("res://scripts/world/district.gd").new()
    root.add_child(scene)
    scene.make(save)
    var player=preload("res://scripts/combat/body.gd").new()
    root.add_child(player)
    player.construct(save.d.look,0)
    player.position=Vector3(0,0,22)
    player.rotation.y=PI
    var cam=Camera3D.new()
    root.add_child(cam)
    cam.position=Vector3(.41,2.47,25.86)
    cam.rotation.x=-.16
    cam.fov=61
    scene.tick(.01,player.position)
    for i in 3:await process_frame
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(OS.get_environment("W")+"/"+RenderingServer.get_current_rendering_method()+".png")
    quit()
