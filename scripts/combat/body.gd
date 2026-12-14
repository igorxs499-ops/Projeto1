extends CharacterBody3D
const MODEL=preload("res://assets/characters/Vigilia.glb")
const MOTION=["Vigil","Walk","Run","Sprint","Side","Back","Creep","Guard"]
var art
var mixer
var tree
var nodes={}
var active=""
var weapon=0
var hp=100.0
var health=100.0
var posture=0.0
var stagger=0.0
var slow=0.0
var burn=0.0
var flash=0.0
var scale_factor=1.0
var flash_mat
var step_timer=0.0
var box
func construct(look,w,skin=-1,sz=1.0):
    scale_factor=sz
    collision_layer=2
    collision_mask=3
    floor_snap_length=.35
    floor_max_angle=1.02
    box=CollisionShape3D.new()
    box.shape=CapsuleShape3D.new()
    box.shape.radius=.32*sz
    box.shape.height=1.83*sz
    box.position.y=.93*sz
    add_child(box)
    art=MODEL.instantiate()
    art.scale=Vector3.ONE*sz
    art.scale.x*=.9 if look[0] else 1.0
    add_child(art)
    mixer=art.get_node("AnimationPlayer")
    flash_mat=StandardMaterial3D.new()
    flash_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    flash_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    flash_mat.albedo_color=Color(1,.54,.25,.52)
    var palette={"skin":["dbab8c","a56448","704135"][look[2]],"eyes":["95ebef","ffb14c","87cd83"][look[3]],"hair":["372328","97412a","ded7c1"][look[4]]}
    if skin<0 and look.size()>6:
        palette.velvet=["af2230","28506b","5b3375","3a6953"][look[6]]
    if skin>=0:
        palette.merge({"velvet":["233346","435c3b","802622","5b3154","17665c","eee0bb","323a41","51413d","3f284d"][skin],"steel":"514961","iron":"332e38","brass":"b59355"})
    var face_shape="Oval" if (look.size()>5 and look[5]) or (look.size()<=5 and look[0]) else "Face"
    for obj in art.find_children("*","MeshInstance3D",true,false):
        var key=str(obj.name)
        nodes[key]=obj
        obj.visible=key in ["Harness","Helm" if look[1]==2 else face_shape,"Hair"+str(look[1])]
        if key=="Mantle":obj.visible=skin<6 and skin!=4
        if key=="Guard":obj.visible=skin not in [1,3,4,5,7,8]
        if key=="Robe":obj.visible=skin==8
        if skin>=0 and skin<6 and key=="Crown"+str(skin):obj.visible=true
        if skin==4:obj.visible=key=="Crown4"
        for i in obj.mesh.get_surface_count():
            var mat=obj.mesh.surface_get_material(i)
            if mat and palette.has(mat.resource_name):
                var copy=mat.duplicate()
                copy.albedo_color=Color(palette[mat.resource_name])
                obj.set_surface_override_material(i,copy)
    equip(w)
    rig_tree()
    animate("Vigil")
func rig_tree():
    for key in MOTION:
        mixer.get_animation(key).loop_mode=Animation.LOOP_LINEAR
    var motion=AnimationNodeBlendSpace1D.new()
    motion.min_space=0
    motion.max_space=8
    for i in 4:
        var n=AnimationNodeAnimation.new()
        n.animation=MOTION[i]
        motion.add_blend_point(n,[0,2.25,4.9,7.4][i],-1,MOTION[i])
    tree=AnimationTree.new()
    art.add_child(tree)
    tree.anim_player=tree.get_path_to(mixer)
    tree.tree_root=motion
    tree.root_node=tree.get_path_to(art)
    tree.active=true
func equip(index):
    weapon=index
    for j in 3:nodes[["Dawn","Vesper","Crook"][j]].visible=j==index
func animate(key,duration=0.0,speed=0.0,force=false):
    if key in ["Vigil","Walk","Run","Sprint"]:
        if not tree.active:tree.active=true
        tree.set("parameters/blend_position",speed)
        active=key
        return
    if active==key and not force:return
    active=key
    tree.active=false
    var rate=mixer.get_animation(key).length/duration if duration>0 else 1.0
    if force and mixer.current_animation==key:mixer.stop()
    mixer.play(key,.095,rate)
func face(v,weight=1.0):
    if v.x*v.x+v.z*v.z>.001:
        rotation.y=lerp_angle(rotation.y,atan2(v.x,v.z),weight)
func forward():return global_transform.basis.z
func flat(v):return Vector3(v.x,0,v.z)
func walk(v,dt):
    velocity.x=move_toward(velocity.x,v.x,32*dt)
    velocity.z=move_toward(velocity.z,v.z,32*dt)
    if not is_on_floor():velocity.y-=22*dt
    elif velocity.y<0:velocity.y=-.3
    move_and_slide()
func timers(dt):
    stagger=max(0.0,stagger-dt)
    slow=max(0.0,slow-dt)
    if flash>0:
        flash-=dt
        if flash<=0:
            for obj in nodes.values():obj.material_overlay=null
func struck():
    flash=.12
    for obj in nodes.values():
        if obj.visible:obj.material_overlay=flash_mat
func sight(to):
    var q=PhysicsRayQueryParameters3D.create(global_position+Vector3.UP*1.22,to+Vector3.UP*1.14,1)
    return get_world_3d().direct_space_state.intersect_ray(q).is_empty()
func die():
    hp=0
    animate("Fall",1.1)
    collision_layer=0
    collision_mask=1
    box.set_deferred("disabled",true)

func _exit_tree():
    for obj in nodes.values():
        if not is_instance_valid(obj):continue
        obj.material_overlay=null
        for idx in obj.get_surface_override_material_count():
            if obj.get_surface_override_material(idx):obj.set_surface_override_material(idx,null)
