extends SceneTree

var g
var dragon
var failures:=0
var count:=0
const RAY=preload("res://scripts/combat/verdrak_ray.gd")

func _initialize() -> void:
    call_deferred("run")

func verify(ok: bool,label: String) -> void:
    count+=1
    if ok:
        print("PASS ",label)
    else:
        failures+=1
        push_error("FAIL "+label)

func make_ray(direction: Vector3):
    var ray=RAY.new()
    ray.begin(dragon,g.hero,direction,26.0)
    g.effects.add_child(ray)
    return ray

func bottom(vertices: PackedVector3Array, joints: PackedInt32Array, weights: PackedFloat32Array) -> float:
    var skin: Skin=dragon.skinned_mesh.skin
    var basis: Array[Transform3D]=[]
    var y:=INF
    for idx in skin.get_bind_count():
        var joint:=skin.get_bind_bone(idx)
        if joint<0:joint=dragon.bones.find_bone(skin.get_bind_name(idx))
        assert(joint>=0)
        basis.append(dragon.bones.get_bone_global_pose(joint)*skin.get_bind_pose(idx))
    var stride:=int(joints.size()/float(vertices.size()))
    for i in vertices.size():
        var point:=Vector3.ZERO
        for k in stride:
            var e:=stride*i+k
            if weights[e]>0:
                point+=(basis[joints[e]]*vertices[i])*weights[e]
        y=minf(y,(dragon.skinned_mesh.global_transform*point).y)
    return y

func run():
    g=load("res://scenes/requiem.tscn").instantiate()
    root.add_child(g)
    current_scene=g
    g.is_test=true
    g.begin_session(97,0,[0,2,0,0,0])
    g.open("play")
    g.switch_zone(5)
    g.hero.position=Vector3(0,.05,-16.6)
    g.d.relic.append(5)
    g.level.refresh()
    await physics_frame
    await physics_frame
    g.advance(1.0/60)
    dragon=g.boss
    verify(dragon!=null and dragon.has_method("mouth"),"Verdrak substitui chefe do Abismo")
    if not dragon:
        quit(1)
        return
    g.open("play")
    verify(dragon.bones.get_bone_count()==91,"esqueleto do dragão Mobile")
    verify(dragon.proxies.size()>=40 and dragon.membranes.size()==10,"colisores de asas, patas, pescoço, cabeça e cauda")
    await physics_frame
    await physics_frame
    var origin: Vector3=dragon.mouth()
    verify(origin.y>.9 and origin.z>dragon.position.z+.9,"sopro origina na mandíbula virada à frente")
    var space=g.get_viewport().world_3d.direct_space_state
    var ray=make_ray(Vector3(0,-1,.22))
    ray.trace(origin,space)
    verify(ray.contact and ray.cast_end.y>.08 and ray.impact.y>.09,"sopro termina antes de tocar o chão")
    verify(ray.cylinder.height<origin.y*1.2 and not ray.did_damage,"geometria do sopro respeita o impacto")
    ray.queue_free()
    var wall=g.level.wall(0,origin.z+2.5,4.0,.35,4.4,0,false)
    g.hero.position=Vector3(0,.05,origin.z+4.8)
    await physics_frame
    await physics_frame
    var max_hp: float=g.hero.hp
    var aim: Vector3=origin.direction_to(g.hero.global_position+Vector3.UP*.91)
    ray=make_ray(aim)
    ray.trace(origin,space)
    verify(ray.contact and ray.cast_end.z<wall.position.z-.1 and not ray.did_damage and g.hero.hp==max_hp,
       "parede impede colisão e dano atrás da cobertura")
    ray.queue_free()
    wall.free()
    await physics_frame
    await physics_frame
    ray=make_ray(aim)
    ray.trace(origin,space)
    verify(ray.contact and ray.did_damage and g.hero.hp<max_hp,"raio sem cobertura atinge o jogador")
    var after: float=g.hero.hp
    g.hero.immune=0
    ray.trace(origin,space)
    verify(g.hero.hp==after,"mesmo sopro não repete dano por quadro")
    ray.queue_free()
    g.hero.position=Vector3(1.7,.05,-19.6)
    await physics_frame
    await physics_frame

    g.effects.breath(dragon,g.hero.global_position+Vector3.UP*.9,26)
    var last_ray=g.effects.rays.back()
    dragon.awake=true
    dragon.hp=1
    g.is_test=false
    dragon.hurt(80,0)
    verify(g.effects.rays.is_empty() and not last_ray.visible,"sopro some imediatamente ao derrotar Verdrak")
    verify(g.mode=="victory" and not g.menus.visible,"animação de morte precede o painel de vitória")

    # Mede os vértices deformados no Godot usando a animação exportada.
    var duration: float=dragon.mixer.get_animation("17_Morte").length
    var lowest:=10.0
    var final_floor:=10.0
    var arrays: Array=dragon.skinned_mesh.mesh.surface_get_arrays(0)
    var baked_count:=0
    for frame in range(0,112):
        var time:=duration*frame/112.0
        dragon.mixer.seek(time,true)
        dragon.mixer.advance(0.0)
        dragon.bones.force_update_all_bone_transforms()
        dragon.update_pose(true)
        var y:=bottom(arrays[Mesh.ARRAY_VERTEX],arrays[Mesh.ARRAY_BONES],arrays[Mesh.ARRAY_WEIGHTS])
        baked_count+=1
        lowest=minf(lowest,y)
        final_floor=y
    print("MEDIÇÃO piso, menor vértice no Godot=",lowest,", pose final=",final_floor,", amostras=",baked_count)
    verify(baked_count==112 and lowest>=-.015,"malha e asas acima do piso durante toda a queda amostrada")
    verify(final_floor<.15,"pose final repousa junto ao piso")
    verify(dragon.collision_layer==2 and is_instance_valid(dragon.box),"corpo continua sólido após a morte")
    var area: Rect2=dragon.arena_limits()
    verify(area.size.x>4 and area.size.y>6,"perímetro de combate respeita envelope das asas e cauda")
    await create_timer(.25).timeout
    verify(g.menus.visible,"painel de vitória aparece após a animação de morte")
    print("RESULTADO ",count," testes de colisão, ",failures," falhas")
    g.audio.shutdown()
    g.scene.queue_free()
    await create_timer(.45).timeout
    quit(failures)
