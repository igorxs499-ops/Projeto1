extends SceneTree
const SOURCE = preload("res://assets/architecture/Claustro.glb")
const ACTOR = preload("res://assets/characters/Vigilia.glb")
func _initialize():
    call_deferred("run")

func character(index):
    var actor = ACTOR.instantiate()
    if index == 0: actor.print_tree_pretty()
    for m in actor.find_children("*","MeshInstance3D",true,false):
        m.visible = str(m.name) in ["Harness","Mantle","Guard",["Dawn","Vesper","Crook"][index%3],"Helm" if index!=1 else "Face","Hair1" if index==1 else "_","Crown"+str(index-2)]
        if index==2 and str(m.name) in ["Crown0","Helm","Oval","Hair0"]:m.visible=str(m.name) in ["Oval","Hair0"]
        if index == 6: m.visible=str(m.name)=="Crown4"
        if index == 1 and str(m.name)=="Robe": m.visible=true
    return actor

func run():
    var catalog=SOURCE.instantiate()
    var items=catalog.find_children("*","MeshInstance3D",true,false)
    var w=Node3D.new()
    root.add_child(w)
    var world=WorldEnvironment.new()
    world.environment=Environment.new()
    world.environment.background_mode=Environment.BG_COLOR
    world.environment.background_color=Color("27323e")
    world.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    world.environment.ambient_light_color=Color("d9e4ff")
    world.environment.ambient_light_energy=0.64
    w.add_child(world)
    for i in [0,1]:
        var l=DirectionalLight3D.new()
        l.rotation_degrees=Vector3(-42,-37 if i==0 else 140,0)
        l.light_color=Color("ffebcf") if i==0 else Color("c3ddff")
        l.light_energy=1.5
        w.add_child(l)
    var camera=Camera3D.new()
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    w.add_child(camera)
    for sheet in range(4):
        var chars=sheet>1
        var cols=4 if chars else 7
        var rows=2 if chars else 5
        camera.position=Vector3(0,0,30)
        camera.size=rows*4.0
        var group=Node3D.new()
        w.add_child(group)
        for i in range(8 if chars else items.size()):
            var pivot=Node3D.new()
            group.add_child(pivot)
            pivot.position=Vector3(((i%cols)-(cols-1)/2.0)*camera.size*float(root.size.x)/root.size.y/cols,((rows-1)/2.0-floori(i/float(cols)))*4,0)
            var obj=character(i) if chars else items[i].duplicate()
            pivot.add_child(obj)
            if chars:
                obj.find_child("AnimationPlayer",true,false).play("Vigil")
                obj.position.y=-1.1
                pivot.scale=Vector3.ONE*(1.1 if i in [3,7] else 1.25)
            else:
                var box=obj.mesh.get_aabb()
                obj.position=-box.get_center()
                pivot.scale=Vector3.ONE*(3.1/box.size[box.size.max_axis_index()])
            pivot.rotation_degrees=Vector3(4 if chars else 16,16 if sheet%2==0 else 148,0)
        await process_frame
        await RenderingServer.frame_post_draw
        root.get_texture().get_image().save_png(OS.get_environment("W")+"/catalog"+str(sheet)+".png")
        group.free()
    catalog.free()
    quit()
