extends SceneTree

const VARIANTS := ["verdrak", "verdrak_lod1", "verdrak_lod2", "verdrak_lod3", "verdrak_mobile"]
const NAMES := ["01_Repouso", "02_Respiracao", "03_Caminhada", "04_Corrida", "05_Rugido", "06_Mordida",
    "07_Garras", "08_Cauda", "09_Sopro", "10_Abrir_Asas", "11_Decolagem", "12_Voo", "13_Planar",
    "14_Mergulho", "15_Pouso", "16_Dano", "17_Morte"]
var checks := 0
var failures := 0

func _initialize() -> void:
    call_deferred("run")

func check(value: bool, label: String) -> void:
    checks += 1
    if value:
        print("PASS ", label)
    else:
        failures += 1
        push_error("FAIL " + label)

func run() -> void:
    var previous_desktop := 1_000_000
    for name in VARIANTS:
        var scene := load("res://assets/%s.glb" % name) as PackedScene
        check(scene != null, name + " importado")
        if scene == null:
            continue
        var model := scene.instantiate()
        root.add_child(model)
        var sk := model.find_children("*","Skeleton3D",true,false).front() as Skeleton3D
        var model_mesh := model.find_children("*","MeshInstance3D",true,false).front() as MeshInstance3D
        var player := model.find_children("*","AnimationPlayer",true,false).front() as AnimationPlayer
        check(sk != null and model_mesh != null and player != null, name + " estrutura e rig")
        if not sk or not model_mesh or not player:
            model.queue_free()
            continue
        check(sk.get_bone_count() >= 75 and model_mesh.skin != null, name + " Skin")
        var tris := int(model_mesh.mesh.surface_get_array_index_len(0)/3.0)
        check(tris > 20000 and tris < 100000, name + " contagem de triângulos " + str(tris))
        if name != "verdrak_mobile":
            check(tris < previous_desktop, name + " LOD reduz triângulos")
            previous_desktop = tris
        var mat := model_mesh.mesh.surface_get_material(0) as BaseMaterial3D
        check(mat != null and mat.albedo_texture != null and mat.normal_texture != null and mat.ao_texture != null
            and mat.roughness_texture != null and mat.metallic_texture != null and mat.emission_texture != null, name + " canais PBR")
        var limit := 1024 if name == "verdrak_mobile" else 2048
        if mat and mat.albedo_texture:
            check(mat.albedo_texture.get_width() == limit, name + " resolução de texturas")
        check(player.get_animation_list().size() == 17,name+" dezessete clipes")
        var tracked := [sk.find_bone("Head"),sk.find_bone("Jaw"),sk.find_bone("WingHand.L"),
            sk.find_bone("Fore.L.Paw"),sk.find_bone("Tail10")]
        check(not -1 in tracked,name+" ossos independentes")
        for motion in NAMES:
            check(player.has_animation(motion), name+" "+motion)
            if not player.has_animation(motion) or -1 in tracked:
                continue
            player.play(motion)
            player.seek(.015,true)
            player.advance(0.0)
            var starts: Array[Transform3D] = []
            for b in tracked:
                starts.append(sk.get_bone_global_pose(b))
            player.seek(player.get_animation(motion).length*.34,true)
            player.advance(0.0)
            var delta := 0.0
            var finite := true
            for i in tracked.size():
                var other := sk.get_bone_global_pose(tracked[i])
                finite = finite and other.is_finite()
                delta = maxf(delta,starts[i].origin.distance_to(other.origin) +
                    starts[i].basis.get_rotation_quaternion().angle_to(other.basis.get_rotation_quaternion()))
            check(finite and delta > .008,name+" movimento em "+motion)
        model.queue_free()
        await process_frame
    print("RESULTADO ",checks," testes, ",failures," falhas")
    quit(failures)
