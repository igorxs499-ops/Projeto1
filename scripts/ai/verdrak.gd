extends "res://scripts/ai/sentinel.gd"
const ASSET=preload("res://assets/creatures/verdrak/verdrak_arena.glb")
const POSE_DATA=preload("res://assets/creatures/verdrak/apoio.gd")
const SIZE=.57
const SAFETY=.035
const CLIPS={
    "Vigil":"01_Repouso","Walk":"03_Caminhada","Run":"04_Corrida","Sprint":"04_Corrida",
    "Claw":"07_Garras","Cleave":"06_Mordida","Invoke":"09_Sopro","Pray":"05_Rugido",
    "Lunge":"06_Mordida","Stagger":"16_Dano","Back":"03_Caminhada","Guard":"01_Repouso",
    "Fall":"17_Morte",
}
var bones: Skeleton3D
var proxies: Array[Dictionary] = []
var membranes: Array[Dictionary] = []
var skinned_mesh: MeshInstance3D
var base_ground := 0.0
var current_motion := ""
var shape_initialized := false
var previous_pose_time := -1.0

func construct(_look,_w,_skin=-1,_sz=1.0):
    scale_factor=1.74
    collision_layer=2
    collision_mask=3
    floor_snap_length=.25
    floor_max_angle=.84
    box=CollisionShape3D.new()
    var trunk:=CapsuleShape3D.new()
    trunk.radius=.66
    trunk.height=2.00
    box.shape=trunk
    box.position=Vector3(0,.72,-.25)
    box.rotation.x=PI*.5
    add_child(box)
    art=ASSET.instantiate()
    art.scale=Vector3.ONE*SIZE
    add_child(art)
    mixer=art.find_children("*","AnimationPlayer",true,false).front()
    bones=art.find_children("*","Skeleton3D",true,false).front()
    skinned_mesh=art.find_children("*","MeshInstance3D",true,false).front()
    nodes={"verdrak":skinned_mesh}
    flash_mat=StandardMaterial3D.new()
    flash_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    flash_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    flash_mat.albedo_color=Color(1,.51,.25,.44)
    for key in ["Vigil","Walk","Run"]:
        mixer.get_animation(CLIPS[key]).loop_mode=Animation.LOOP_LINEAR
    # O ancestral usa AnimationTree para os outros guardiões.
    tree=AnimationTree.new()
    tree.active=false
    add_child(tree)
    # Volumes físicos de cabeça, pescoço, quatro patas, cauda, braços e dedos alares.
    add_proxy("Head",.19,1.0)
    for i in range(1,5):add_proxy("Neck%d"%i,.19,1.02)
    for i in range(1,13):add_proxy("Tail%02d"%i,maxf(.029,.26-i*.025),1.05)
    for side in ["L","R"]:
        for limb in ["Fore","Hind"]:
            add_proxy(limb+"."+side+".Upper",.19,1.05)
            add_proxy(limb+"."+side+".Lower",.116,1.02)
            add_proxy(limb+"."+side+".Paw",.111,1.04)
        add_proxy("WingArm."+side,.11,1.01)
        add_proxy("WingFore."+side,.086,1.04)
        for d in range(1,6):
            add_proxy("FlightDigit%d.1.%s"%[d,side],.068,1.02)
            add_proxy("FlightDigit%d.3.%s"%[d,side],.044,1.08)
            var panel:=CollisionShape3D.new()
            add_child(panel)
            membranes.append({"node":panel,"digit":d,"side":side})
    animate("Vigil")
    mixer.advance(0)
    update_pose(true)

func add_proxy(key: String, radius: float, extent: float) -> void:
    var idx := bones.find_bone(key)
    assert(idx>=0,key)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius=radius
    collision.shape=capsule
    add_child(collision)
    proxies.append({"index":idx,"name":key,"collider":collision,"radius":radius,"extent":extent,
        "length":bone_length(key)})

func bone_length(key: String) -> float:
    var lengths={"Head":1.3,"Neck1":.65,"Neck2":.72,"Neck3":.64,"Neck4":.52,
        "WingArm":2.13,"WingFore":2.42,"Upper":.92,"Lower":.81,"Paw":.38,
        "Tail01":.7,"Tail02":.77,"Tail03":.82,"Tail04":.89,"Tail05":.99,"Tail06":.82,
        "Tail07":.75,"Tail08":.53,"Tail09":.47,"Tail10":.33,"Tail11":.35,"Tail12":.42}
    if lengths.has(key):return lengths[key]
    var first:=key.get_slice(".",0)
    if lengths.has(first):return lengths[first]
    if first.begins_with("FlightDigit"):
        var digit:=int(first.right(1))-1
        return [2.10,2.39,2.79,3.12,2.83][digit] if key.get_slice(".",1)=="1" else [1.38,1.61,1.45,1.08,1.39][digit]
    return lengths.get(key.get_slice(".",2),.42)

func animate(key,duration=0.0,speed=0.0,force=false):
    if key=="Walk" and speed<.17:key="Vigil"
    var clip: String=CLIPS[key]
    if clip==current_motion and not force:
        return
    current_motion=clip
    active=key
    var playback: float=mixer.get_animation(clip).length/duration if duration>0 else 1.0
    mixer.play(clip,0.0,playback)
    if force:mixer.seek(0.0,true)
    if bones:update_pose(true)

func arena_limits() -> Rect2:
    var margin: float=POSE_DATA.RAIO*SIZE+.17
    return Rect2(Vector2(-8.3+margin,-30.05+margin),Vector2(16.6-margin*2,17.40-margin*2))

func walk(v,dt):
    var a:=arena_limits()
    var next:=Vector2(position.x+v.x*dt,position.z+v.z*dt).clamp(a.position,a.end)
    var requested:=Vector3((next.x-position.x)/dt,0,(next.y-position.z)/dt)
    super.walk(requested,dt)
    # Atenuação de um quadro assegura que a aceleração também respeite o perímetro.
    position.x=clampf(position.x,a.position.x,a.end.x)
    position.z=clampf(position.z,a.position.y,a.end.y)
    base_ground=position.y
    update_pose()

func support_at(clip: String, time: float) -> float:
    var samples: Array=POSE_DATA.MINIMOS[clip]
    var index:=clampf(time*POSE_DATA.HZ,0,samples.size()-1)
    var low:=floori(index)
    # Mínimo conservador entre as amostras vizinhas do Blender.
    return minf(samples[low],samples[mini(samples.size()-1,low+1)])

func update_pose(force=false) -> void:
    if not bones or current_motion.is_empty():return
    var time:=0.0
    if mixer.is_playing() and mixer.current_animation==current_motion:
        time=mixer.current_animation_position
    elif shape_initialized and hp<=0:
        time=mixer.get_animation(current_motion).length
    if not force and absf(time-previous_pose_time)<.00001:return
    previous_pose_time=time
    var lowest:=support_at(current_motion,time)*SIZE
    var floor_offset: float=SAFETY-lowest-base_ground
    art.position.y=floor_offset if hp<=0 else maxf(0.0,floor_offset)
    # A pose e os volumes usam a mesma transformação local, inclusive após a morte.
    for entry in proxies:
        var pose:=bones.get_bone_global_pose(entry.index)
        var a:=to_local(bones.to_global(pose.origin))
        var b:=to_local(bones.to_global(pose*Vector3(0,entry.length*entry.extent,0)))
        var r: float=entry.radius
        a.y=maxf(a.y,r+.030-base_ground)
        b.y=maxf(b.y,r+.030-base_ground)
        var collider: CollisionShape3D=entry.collider
        var stem:=b-a
        collider.shape.height=stem.length()+2*r
        collider.transform=Transform3D(Basis(Quaternion(Vector3.UP,stem.normalized())) if stem.length_squared()>.00001 else Basis.IDENTITY,(a+b)*.5)
    update_membranes()
    shape_initialized=true

func _physics_process(_delta: float) -> void:
    if not is_node_ready() or not bones:return
    if hp<=0 or (g.mode=="play" and awake):
        update_pose()

func posed_point(key: String, distance=0.0) -> Vector3:
    var point: Vector3=bones.get_bone_global_pose(bones.find_bone(key))*(Vector3.UP*distance)
    return to_local(bones.to_global(point))

func membrane_edge(digit: int,side: String) -> Array[Vector3]:
    if digit==6:
        return [posed_point("WingFore."+side,1.11),posed_point("WingArm."+side,1.33),posed_point("Haunch")+Vector3(.26 if side=="L" else -.26,.23,-.41)]
    var prefix:="FlightDigit"+str(digit)+"."
    var end_length: float=[1.38,1.61,1.45,1.08,1.39][digit-1]
    return [posed_point(prefix+"2."+side),posed_point(prefix+"3."+side),posed_point(prefix+"3."+side,end_length*.89)]

func update_membranes() -> void:
    for panel in membranes:
        var wrist:=posed_point("WingHand."+panel.side)
        var a:=membrane_edge(panel.digit,panel.side)
        var b:=membrane_edge(panel.digit+1,panel.side)
        var p:=PackedVector3Array()
        var border:=wrist.lerp(a[2].lerp(b[2],.5),.85)
        for point in [wrist.lerp(a[0],.13),a[0],a[1],a[2],border,b[2],b[1],b[0]]:
            for offset in [-.022,.022]:
                p.append(Vector3(point.x,maxf(.049-base_ground,point.y)+offset,point.z))
        if panel.node.shape==null:
            var hull:=ConvexPolygonShape3D.new()
            hull.points=p
            panel.node.shape=hull
        else:
            panel.node.shape.points=p

func mouth() -> Vector3:
    var b:=bones.get_bone_global_pose(bones.find_bone("Head"))
    # A ponta fica à frente da cápsula da cabeça e segue o movimento do crânio.
    return bones.to_global(b*Vector3(0,1.50,-.018))

func intersects_shot(a: Vector3,b: Vector3) -> bool:
    var trace:=PhysicsRayQueryParameters3D.create(a,b,2)
    var result:=get_world_3d().direct_space_state.intersect_ray(trace)
    return result.get("collider")==self

func release():
    if pattern not in [2,5]:
        super.release()
        return
    g.effects.breath(self,g.hero.global_position+Vector3.UP*.83,33.0 if phase==1 else 40.0)
    g.audio.play("slash",position)
    state="recover"
    window=1.19

func die():
    hp=0
    velocity=Vector3.ZERO
    g.effects.stop_breath(self)
    base_ground=position.y
    animate("Fall",2.56,0,true)
    # Os volumes permanecem sólidos. O cadáver não recebe dano.
    update_pose(true)
