extends Node3D
const KIT=preload("res://assets/architecture/Claustro.glb")
const C=preload("res://resources/chronicle.gd")
var kit={}
var opts
var d
var z
var rng=RandomNumberGenerator.new()
var obstacles=[]
var points={}
var torches=[]
var lights=[]
var batches={}
var env
var sun
var sky
var firmament
var gate
var barrier
var nav
var weather
var time=0.0
var grove
var npc_at
var ground
var goal
var crop
var state=-1
var tint
var detail
func make(profile,shared_sky=null):
    firmament=shared_sky if shared_sky!=null else Sky.new()
    d=profile.d
    z=d.zone
    opts=profile.options
    detail=opts.detail
    rng.seed=821+z*931
    var scene=KIT.instantiate()
    for obj in scene.get_children():
        if obj is MeshInstance3D:kit[str(obj.name)]=obj.mesh
    scene.free()
    if z==2:
        for key in ["Moor","Rock1","Road"]:
            var copy=kit[key].duplicate()
            var mat=copy.surface_get_material(0).duplicate()
            mat.albedo_color=Color("e2f6ff") if key!="Road" else Color("b9c3cf")
            copy.surface_set_material(0,mat)
            kit[key]=copy
    atmosphere()
    landscape()
    landmarks()
    arena()
    furnishing()
    populate()
    batch()
    navigation()
    refresh()
func model(key,p,yaw=0.0,s=1.0):
    var m=MeshInstance3D.new()
    m.mesh=kit[key]
    add_child(m)
    m.position=p
    m.rotation.y=yaw
    m.scale=Vector3.ONE*s
    return m
func instance(key,p,scale3,yaw=0.0):
    if not batches.has(key):batches[key]=[]
    batches[key].append(Transform3D(Basis(Vector3.UP,yaw).scaled_local(scale3),p))
func batch():
    for key in batches:
        var obj=MultiMeshInstance3D.new()
        var mm=MultiMesh.new()
        mm.transform_format=MultiMesh.TRANSFORM_3D
        mm.mesh=kit[key]
        mm.instance_count=batches[key].size()
        for i in mm.instance_count:mm.set_instance_transform(i,batches[key][i])
        obj.multimesh=mm
        if key in ["Sedge","Moor","Road","Bloom"]:obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if key=="Sedge":
            var m=ShaderMaterial.new()
            m.shader=preload("res://shaders/sedge.gdshader")
            m.set_shader_parameter("hue",Color("92a790") if z in [2,3] else Color("978155"))
            obj.material_override=m
        if key in ["Shard","Elder","AshTree","Spruce","Rock0","Rock1","Rock2","Sedge"]:
            obj.lod_bias=.58 if detail<2 else 1.0
        if detail<2 and key in ["Elder","AshTree","Spruce","Rock0","Rock1","Rock2","Watch","Rampart","Cairn"]:
            obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(obj)
func wall(x,y,w,h,tall=5.0,height=0.0,add_nav=true):
    var b=StaticBody3D.new()
    var shape=CollisionShape3D.new()
    shape.shape=BoxShape3D.new()
    shape.shape.size=Vector3(w,tall,h)
    b.position=Vector3(x,height+tall*.5,y)
    b.add_child(shape)
    add_child(b)
    if add_nav:obstacles.append(Rect2(x-w/2.0-.44,y-h/2.0-.44,w+.88,h+.88))
    return b
func atmosphere():
    var cfg=C.ZONES[z]
    tint=Color(cfg.fog).darkened(.28)
    env=Environment.new()
    var we=WorldEnvironment.new()
    if not firmament.sky_material:
        sky=ShaderMaterial.new()
        sky.shader=preload("res://shaders/firmament.gdshader")
        firmament.radiance_size=Sky.RADIANCE_SIZE_64
        firmament.sky_material=sky
    else:sky=firmament.sky_material
    sky.set_shader_parameter("horizon",tint.lightened(.28))
    sky.set_shader_parameter("zenith",tint.darkened(.72))
    sky.set_shader_parameter("glow",Color(cfg.accent))
    env.sky=firmament
    env.background_mode=Environment.BG_SKY
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=tint.lightened(.26)
    env.ambient_light_energy=.84
    env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
    env.fog_enabled=true
    env.fog_density= .019 if z not in [3,5] else .023
    env.fog_light_color=tint
    env.fog_sky_affect=.17
    env.fog_light_energy= .84
    env.fog_aerial_perspective=.28
    env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
    env.tonemap_exposure= .91
    env.adjustment_enabled=true
    env.adjustment_contrast=1.06
    env.adjustment_saturation=.98
    we.environment=env
    add_child(we)
    sun=DirectionalLight3D.new()
    add_child(sun)
    sun.light_color=Color(cfg.light)
    sun.rotation_degrees=Vector3(-29,-144,0)
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
    sun.directional_shadow_max_distance=43
    sun.shadow_bias=.055
    sun.shadow_normal_bias=1.45
    var rim=DirectionalLight3D.new()
    add_child(rim)
    rim.light_color=Color("bccff7")
    rim.rotation_degrees=Vector3(-32,-38,0)
    rim.light_energy=.24
    weather=CPUParticles3D.new()
    add_child(weather)
    weather.amount=240 if detail==0 else 630
    weather.lifetime=3
    weather.preprocess=2.8
    weather.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
    weather.emission_box_extents=Vector3(11,6,11)
    var rain=z in [1,3]
    weather.gravity=Vector3(.24,-6 if rain else (-1.3 if z==2 else .29),0)
    weather.direction=Vector3(1,-.1,.1)
    weather.initial_velocity_min=.28
    weather.initial_velocity_max=1.2
    weather.mesh=QuadMesh.new()
    weather.mesh.size=Vector2(.013,.29) if rain else Vector2(.034,.034)
    var weather_color=Color("aac4cf69") if rain else (Color("e0ebffdd") if z==2 else Color(cfg.accent+"d8"))
    var soft=ShaderMaterial.new()
    soft.shader=preload("res://shaders/motes.gdshader")
    soft.set_shader_parameter("tint",weather_color)
    weather.mesh.material=soft
    weather.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    apply_quality()
func apply_quality():
    detail=opts.detail
    weather.emitting=opts.weather
    var high=RenderingServer.get_current_rendering_method()=="forward_plus" and detail==2
    env.ssao_enabled=high
    env.ssao_radius=1.1
    env.ssao_intensity=1.45
    env.glow_enabled=high
    env.glow_intensity=.34
    env.glow_strength=.77
    env.ssr_enabled=high and z==3
    env.volumetric_fog_enabled=high and opts.weather
    env.volumetric_fog_density=.006
    env.volumetric_fog_albedo=tint.lightened(.27)
    env.volumetric_fog_length=58
    env.fog_density=(.012 if high else .019) if z not in [3,5] else .023
    sun.shadow_enabled=detail>0
    sun.directional_shadow_max_distance=44 if detail==2 else 24
    get_viewport().scaling_3d_scale=float(opts.scale)
    get_viewport().msaa_3d=Viewport.MSAA_2X if detail==2 else Viewport.MSAA_DISABLED
func landscape():
    ground=wall(0,-3,54,78,.6,-.62,false)
    for x in range(-24,25,8):
        for y in range(-40,34,8):instance("Moor",Vector3(x,-.027,y),Vector3.ONE)
    for x in [-1,1]:wall(21*x,-3,1,69,9)
    wall(0,28,44,1,9)
    wall(0,-35,44,1,9)
    for y in range(-34,27,4):
        var n=3 if y<-12 else (2 if (y>=14 or z in [1,4]) else 1)
        for x in range(-n+1,n):
            instance("Road",Vector3(x*4,0,y),Vector3.ONE)
    for y in [6,-6]:
        for x in [-16,-12,-8,-4,4,8,12,16]:
            if z in [1,4] and abs(x)==4:continue
            instance("Road",Vector3(x,-.009,y),Vector3.ONE)
    if z==3:
        var pool=MeshInstance3D.new()
        pool.mesh=PlaneMesh.new()
        pool.mesh.size=Vector2(44,66)
        var shader=ShaderMaterial.new()
        shader.shader=preload("res://shaders/water.gdshader")
        pool.material_override=shader
        add_child(pool)
        pool.position=Vector3(0,.016,-4)
    # Horizon skyline and glacial ridge.
    for i in 45:
        if detail==0 and i%2==1:continue
        var a=i*TAU/45
        var r=rng.randf_range(61,79)
        var h=rng.randf_range(6,16)*(1.82 if z==2 else 1.0)
        var p=Vector3(cos(a)*r,-2,sin(a)*r)
        instance("Rock1" if z==2 else "Rock0",p,Vector3(12,h,9),a)
        if i%4==0 and z in [0,1,4] and abs(p.x)>15:
            instance("Watch",p+Vector3.UP*h,Vector3.ONE*rng.randf_range(.91,1.72),a)
    for sign_x in [-1,1]:
        for j in range(16):
            var y=-34+4*j
            var x=(22+rng.randf_range(.2,3.9))*sign_x
            var p=Vector3(x,-.16,y)
            if z in [1,4]:
                if j%2==0:instance("Rampart",p,Vector3(1.1,1.8,1),PI/2)
                if j%4==0:instance("Watch",p,Vector3.ONE*1.1,PI/2)
            else:
                instance("Rock"+str(1 if z==2 else j%3),p,Vector3(3.6,rng.randf_range(2.5,9),4.8),rng.randf()*TAU)
                if z==5:
                    if j%2:continue
                    instance("Shard",p,Vector3.ONE*rng.randf_range(3,7))
                    instance("Rock2",Vector3(x*.61,17,y),Vector3(14,7,8),1)
                elif j%2==0 or detail==2:
                    instance("Spruce" if z==2 else "Elder",p,Vector3.ONE*rng.randf_range(1,1.46),rng.randf()*TAU)
    for i in 1250 if detail else 600:
        var x=rng.randf_range(-21,21)
        var y=rng.randf_range(-34,26)
        if abs(x)<2.24 or (abs(x)<10 and y< -13):continue
        var p=Vector3(x,0,y)
        var k="Sedge"
        var s=rng.randf_range(.55,1.45)
        if i%7==0 or z in [4,5]:
            k="Rock"+str(i%3)
            s*=.16 if i%2 else .31
            p.y=-s*.41
        if not (z==4 and i>422):instance(k,p,Vector3.ONE*s,rng.randf()*TAU)
func flame(p,sz=1.0):
    var f=model("Fire",p,0,sz)
    torches.append([f,sz])
    var a=OmniLight3D.new()
    a.light_color=Color("ff873a")
    a.omni_range=5.9*sz
    a.light_energy=3.3
    add_child(a)
    a.position=p+Vector3.UP*.36
    lights.append(a)
func arch(at):
    instance("Arch",Vector3(0,0,at),Vector3.ONE)
    for side in [-1,1]:
        wall(side*3,at,1.28,1.22)
        instance("Pennant",Vector3(side*4.5,0,at+.67),Vector3.ONE)
        instance("Sconce",Vector3(side*2.5,0,at+1.1),Vector3.ONE)
        flame(Vector3(side*2.5,1.71,at+1.1))
func landmarks():
    arch(13)
    arch(-12)
    if z in [0,2,3,5]:
        for side in [-1,1]:
            for j in range(3):
                instance("Pillar",Vector3(side*(10+j*1.4),0,-18-j*7),Vector3.ONE*rng.randf_range(.83,1.39))
                wall(side*(10+j*1.4),-18-j*7,1.1,1.1)
    if z==4:
        for side in [-1,1]:
            for j in 6:
                var p=Vector3(11*side,0,-32+j*3.6)
                instance("Pillar",p,Vector3(1.6,2.6,1.6))
                wall(p.x,p.z,1.68,1.68)
            instance("Basilica",Vector3(19*side,0,-23),Vector3(1,1,1),-side*PI/2)
        for y in [-32,-25,-18]:
            instance("Arch",Vector3(0,0,y),Vector3(3.6,2.2,1.5))
    gate=model("Gate",Vector3(0,0,-12))
    barrier=wall(0,-12,5.8,.47,6,0,false)
    for side in [-1,1]:
        wall(12*side,-12,17,1.5,8)
        for x in [7.4,15.35,23.25]:instance("Rampart",Vector3(side*x,0,-12),Vector3.ONE)
        instance("Watch",Vector3(side*16,0,-14.6),Vector3.ONE,side*-.2)
        for y in [-30,-17,17,24]:
            var x=side*(7.8 if y<0 else 6.8)
            instance("Sconce",Vector3(x,0,y),Vector3.ONE)
            flame(Vector3(x,1.7,y))
        for i in 4:
            instance("Cairn",Vector3(side*(4.6+i*.93),0,10-i*.91),Vector3.ONE,side*-.44)
    var placements=[
        [[-9,17],[-9,6],[10,2],[14,-5],[-15,13],[13,17],[-6,-6],[10,10]],
        [[-9,17],[-12,7],[10,15],[16,-2],[-13,-4],[7,-5]],
        [[-10,16],[10,10],[-6,5],[13,0],[-5,-5],[15,21],[-16,6]],
        [[-15,14],[-6,5],[7,8],[-12,-6],[15,3],[-8,18],[6,-5]],
        [[-7,17],[7,17],[-7,8],[7,8],[-8,0],[8,0],[-7,-7],[7,-7]],
        [[-13,15],[10,10],[-8,5],[7,3],[16,-4],[-6,-5],[-17,1]]][z]
    for i in placements.size():
        var p=Vector3(placements[i][0],0,placements[i][1])
        var key=["Elder","Manor","Rock1","Ruin","Pillar","Shard"][z]
        if z==0 and i in [3,4]:key="AshTree"
        if z==3 and i%2:key="Elder"
        var s=[1.13,1,2.16,1.36,1.57,2.14][z]
        var angle=(-sign(p.x)*PI/2) if z==1 else rng.randf_range(-.42,.42)
        instance(key,p,Vector3.ONE*s,angle)
        var size=[1.37,5.1,3.4,3.35 if key=="Ruin" else 1.4,1.56,2.15][z]
        wall(p.x,p.z,size,6 if z==1 else (1.37 if key=="Ruin" else size),7)
        if z==2:instance("Spruce",p+Vector3.UP*1.6,Vector3.ONE*1.33)
    if z in [0,2,3,5]:
        for side in [-1,1]:
            for j in 12:
                if j%2 and detail==0:continue
                var p=Vector3(side*rng.randf_range(17.8,20.8),0,-28+4.5*j)
                instance(["Elder","","Spruce","Elder","","Shard"][z],p,Vector3.ONE*rng.randf_range(1,2.3),rng.randf()*TAU)
                wall(p.x,p.z,1.36,1.36)
    var pt=C.ZONES[z].point
    goal=Vector3(pt[0],0,pt[1])
    instance("Ruin",goal+Vector3(0,0,-1.61),Vector3.ONE)
    wall(goal.x,goal.z-1.61,3.81,1)
    for i in 7:
        instance("Bloom",Vector3(lerpf(0,goal.x,i/7.0),.02,lerpf(7,goal.z,i/7.0)),Vector3.ONE)
func populate():
    npc_at=Vector3(3.35,0,17.24)
    points["npc"]=npc_at
    points["rest"]=Vector3(-2.76,0,19.8)
    points["exit"]=Vector3(0,.73,-33.14)
    for key in ["rest","exit"]:
        var p=points[key]
        instance("Shrine",p,Vector3.ONE)
        flame(p+Vector3.UP*1.54,1.34)
        wall(p.x,p.z,1.22,1.22,1.41)
    points["page"]=Vector3(-4.5,0,10.42)
    points["gate"]=Vector3(0,0,-11.58)
    if z not in d.relic:
        points["relic"]=goal
        model("Coffer",goal)
        model("Bloom",goal+Vector3.UP*.67,0,1.49)
    var alt=Vector3(-sign(goal.x)*14,0,-7.6 if z!=3 else 1)
    if z not in d.chest:
        points["chest"]=alt
        model("Coffer",alt)
    if z not in d.ashes and z not in d.side:
        points["ashes"]=Vector3(5.9,0,8.6)
        model("Shard",points.ashes,0,.58)
    for i in 3:
        var id="herb"+str(i)
        if str(z)+id in d.herbs:continue
        points[id]=[Vector3(-6,0,13.5),Vector3(5,0,-3),Vector3(-10,0,-8)][i]
        model("Bloom",points[id],0,1.54)
func refresh():
    var opened=z in d.relic
    barrier.get_child(0).set_deferred("disabled",opened)
    if opened:
        if state==-1:gate.position.y=8
        else:gate.create_tween().tween_property(gate,"position:y",8.0,1.9)
        points.erase("gate")
    state=int(opened)
func collect(key):
    if not points.has(key):return
    for child in get_children():
        if child is MeshInstance3D and child.position.distance_to(points[key])<.8:child.queue_free()
    points.erase(key)
func navigation():
    nav=NavigationRegion3D.new()
    var mesh=NavigationMesh.new()
    var vertices=PackedVector3Array()
    for y in range(-35,29):
        for x in range(-21,22):vertices.append(Vector3(x,0,y))
    mesh.vertices=vertices
    for y in range(-35,28):
        for x in range(-21,21):
            var passable=true
            for rect in obstacles:
                if rect.has_point(Vector2(x+.5,y+.5)):
                    passable=false
                    break
            if passable:
                var i=(y+35)*43+x+21
                mesh.add_polygon(PackedInt32Array([i,i+1,i+44,i+43]))
    NavigationServer3D.map_set_use_async_iterations(get_world_3d().navigation_map,false)
    NavigationServer3D.region_set_use_async_iterations(nav.get_rid(),false)
    nav.navigation_mesh=mesh
    add_child(nav)
func tick(delta,p):
    time+=delta
    var day=.79+.21*cos(d.time*.012)
    var flash=pow(max(0.0,sin(time*.41)),1600) if opts.weather and z in [1,2] else 0.0
    sun.light_energy=(1.19 if z!=5 else .71)*day+flash*2
    env.ambient_light_energy=.66*day+.07
    sky.set_shader_parameter("daylight",day+flash*.46)
    weather.position=p+Vector3.UP*4
    for i in torches.size():
        var fire=torches[i]
        var v=sin(time*6+i)+.61*sin(time*11+i)
        fire[0].scale.y=fire[1]*(1+.17*v)
        fire[0].rotation.y=time*1.13+i
        lights[i].visible=lights[i].position.distance_squared_to(p)<(390 if detail>0 else 96)
        lights[i].light_energy=2.09+v*.32

func arena():
    # Santuário elevado e rampa de colisão contínua sob os seis degraus.
    instance("Road",Vector3(0,.72,-33.52),Vector3(1.07,2.96,1))
    instance("Stair",Vector3(0,0,-31.35),Vector3.ONE,PI)
    wall(0,-33.52,4.25,4,.72,0,false)
    var ramp=wall(0,-30.82,4.26,1.94,.11,.247,false)
    ramp.rotation.x=.422
    for side in [-1,1]:
        instance("Effigy",Vector3(3.45*side,.02,-32.6),Vector3.ONE*1.25,-side*.29)
        wall(side*3.45,-32.6,1.83,1.61)
        for j in range(3):
            var p=Vector3((9.35+j%2*2.8)*side,-.01,-28.7+j*5.81)
            match z:
                0:
                    instance("Elder",p,Vector3.ONE*1.1,j*1.9)
                    instance("Bloom",p+Vector3(-1.4*side,0,0),Vector3.ONE*1.8)
                1:
                    instance("Pennant",p,Vector3.ONE*1.42)
                    instance("Rampart",p+Vector3(side*5,0,0),Vector3.ONE,PI/2)
                2:
                    instance("Shard",p,Vector3.ONE*2.55)
                    instance("Spruce",p+Vector3(side*2,0,1),Vector3.ONE*1.28)
                3:instance("Ruin",p,Vector3.ONE,-side*1.38)
                4:instance("Effigy",p+Vector3(-side*2,0,0),Vector3.ONE*1.51,-side*1.42)
                5:instance("Shard",p,Vector3(2.42,4.21,2.21))
            wall(p.x-2*side if z==4 else p.x,p.z,1.46,1.46,4.2)
    match z:
        0:
            instance("Mother",Vector3(0,-.2,-38.2),Vector3.ONE*1.18)
            for side in [-1,1]:instance("Watch",Vector3(15*side,0,-41),Vector3.ONE*.91)
        1:
            for side in [-1,1]:
                instance("Watch",Vector3(7*side,0,-37),Vector3.ONE*1.57)
                instance("Arch",Vector3(6*side,0,-31),Vector3.ONE)
            instance("Basilica",Vector3(0,0,-51),Vector3.ONE*1.31)
        2:
            for side in [-1,1]:
                instance("Watch",Vector3(11*side,0,-38),Vector3.ONE)
                instance("Rampart",Vector3(6*side,0,-36),Vector3(1.54,1.99,1))
            instance("Vault",Vector3(0,0,-35),Vector3.ONE)
        3:
            for side in [-1,1]:instance("Belfry",Vector3(7.4*side,0,-32),Vector3.ONE*1.41)
            instance("Belfry",Vector3(0,0,-39),Vector3.ONE*2.4)
        4:
            instance("Basilica",Vector3(0,0,-42),Vector3.ONE*1.27)
            for j in [1,8,15]:instance("Vault",Vector3(0,0,j),Vector3(1.48,1.42,1.1))
        5:
            for j in range(4):
                instance("Vault",Vector3(0,0,-33-j*4),Vector3(1.45,1.21,1))
            instance("Shard",Vector3(0,-1,-48),Vector3.ONE*10.4)
func furnishing():
    instance("Rest",Vector3(4.29,0,15.66),Vector3.ONE,-.62)
    wall(4.29,15.66,2.13,1.18,1.04)
    if z==1:
        for p in [Vector3(6,0,8),Vector3(-7,0,0),Vector3(14,0,21)]:
            instance("Market",p,Vector3.ONE)
            wall(p.x,p.z,3.71,1.94,2.76)
            instance("Crate",p+Vector3(2.42,0,0),Vector3.ONE,.13)
            instance("Keg",p+Vector3(2,0,1.47),Vector3.ONE)
    elif z==2:
        instance("Belfry",Vector3(13,0,17),Vector3.ONE)
        for side in [-1,1]:
            instance("Rampart",Vector3(side*13,0,-10.81),Vector3(1.5,1.9,1))
    elif z==3:
        instance("Belfry",Vector3(13,-.72,13),Vector3.ONE*.97)
        for side in [-1,1]:instance("Manor",Vector3(15*side,-3,21),Vector3.ONE,-side*.34)
    elif z==0:
        for side in [-1,1]:
            for n in 6:
                instance("Cairn",Vector3(side*(10+n%3*1.42),-.04,8.86+int(n/3)*1.78),Vector3.ONE*.84,side*.36)
    elif z==5:
        for j in [1,8,15]:instance("Vault",Vector3(0,0,j),Vector3(1.56,1.16,1))
    for p in [Vector3(-4.6,0,21),Vector3(-5.3,0,-9.3),Vector3(16,0,9.43)]:
        instance("Crate",p,Vector3.ONE*.94,.35)
        instance("Keg",p+Vector3(.99,0,.34),Vector3.ONE*.78)
        wall(p.x+.43,p.z,1.67,1.05,1.02)

func _exit_tree():
    for obj in get_children():
        if obj is GeometryInstance3D and obj.material_override:
            obj.material_override=null
