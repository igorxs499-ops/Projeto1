extends Node3D
const BREATH=preload("res://scripts/combat/verdrak_ray.gd")
var rays=[]
var shots=[]
var g
var pool=[]
func glow(color):
    var m=StandardMaterial3D.new()
    m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    m.albedo_color=color
    m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    m.cull_mode=BaseMaterial3D.CULL_DISABLED
    return m
func spark(p,color):
    var a
    if pool.is_empty():
        a=CPUParticles3D.new()
        a.emitting=false
        a.one_shot=true
        a.amount=22
        a.explosiveness=.91
        a.lifetime=.43
        a.spread=165
        a.direction=Vector3.UP
        a.initial_velocity_min=1.1
        a.initial_velocity_max=4.3
        a.gravity=Vector3.DOWN*5
        a.mesh=QuadMesh.new()
        a.mesh.size=Vector2(.048,.093)
        a.mesh.material=glow(color)
        a.mesh.material.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
        add_child(a)
        a.finished.connect(func():pool.append(a))
    else:a=pool.pop_back()
    a.position=p
    a.mesh.material.albedo_color=color
    a.restart()
    a.emitting=true
func sweep(p,yaw,reach,color,ring):
    var mesh=ImmediateMesh.new()
    var obj=MeshInstance3D.new()
    obj.mesh=mesh
    var m=glow(color)
    mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,m)
    for i in 49:
        var a=i/48.0*TAU if ring else -1.27+2.54*i/48.0
        var v=Vector3(sin(a),0,cos(a))
        var y=.083 if ring else 1.28-i*.012
        mesh.surface_add_vertex(v*reach+Vector3.UP*y)
        mesh.surface_add_vertex(v*(reach-.17)+Vector3.UP*(y+.066))
    mesh.surface_end()
    add_child(obj)
    obj.position=p
    obj.rotation.y=yaw
    obj.scale=Vector3(.1,1,.1) if ring else Vector3(.76,1,.76)
    var t=obj.create_tween()
    var life=.41 if ring else .19
    t.tween_property(obj,"scale",Vector3.ONE,life)
    t.parallel().tween_property(m,"albedo_color:a",0,life)
    t.tween_callback(obj.queue_free)
func launch(p,dir,el,value,hostile,owner_node):
    var m=g.level.model("Shard",p,0,.21)
    var color=Color("ff6042") if hostile else Color(g.C.SPELLS[el][3])
    m.material_override=glow(color)
    var a=OmniLight3D.new()
    a.light_energy=16
    a.omni_range=10
    a.light_color=color
    m.add_child(a)
    shots.append({"node":m,"v":dir.normalized()*(7.3 if hostile else 15.5),"e":el,"power":value,"evil":hostile,"owner":owner_node,"ttl":2.42})
func breath(source,target,power):
    var ray=BREATH.new()
    ray.begin(source,g.hero,source.mouth().direction_to(target),power)
    add_child(ray)
    ray.advance(0.0)
    rays.append(ray)

func stop_breath(source) -> void:
    for ray in rays.duplicate():
        if ray.owner_boss==source:
            ray.hide()
            ray.queue_free()
            rays.erase(ray)

func tick(dt):
    for ray in rays.duplicate():
        ray.advance(dt)
        if not ray.active_ray:rays.erase(ray)
    for s in shots.duplicate():
        var m=s.node
        var p=m.position
        s.ttl-=dt
        var end: Vector3=p+s.v*dt
        var q=PhysicsRayQueryParameters3D.create(p,end,1)
        q.hit_from_inside=true
        var hit=get_world_3d().direct_space_state.intersect_ray(q)
        var stop=not hit.is_empty()
        m.position=hit.position if stop else end
        if stop and hit.normal.length_squared()>.1:
            m.position+=hit.normal*.18
        m.rotation.z+=dt*7
        if not stop:
            for target in ([g.hero] if s.evil else g.enemies):
                if target.hp<=0 or (not s.evil and target.boss and not target.awake):continue
                var center=target.position+Vector3.UP*1.15
                var near=Geometry3D.get_closest_point_to_segment(center,p,m.position)
                if near.distance_to(center)>.67*target.scale_factor:
                    if not target.has_method("intersects_shot") or not target.intersects_shot(p,m.position):continue
                if s.evil:g.hero.receive(s.owner,s.power,23)
                else:
                    target.hurt(s.power,29,s.e)
                    if s.e in [0,2]:
                        for other in g.enemies:
                            if other!=target and other.hp>0 and other.position.distance_to(target.position)<(6 if s.e==2 else 3.6) and target.sight(other.position):
                                other.hurt(s.power*.66,19,s.e)
                                if s.e==2:break
                stop=true
                break
        if stop or s.ttl<=0:
            spark(m.position,m.material_override.albedo_color)
            m.queue_free()
            shots.erase(s)
func telegraph(center,radius,color):
    var obj=MeshInstance3D.new()
    var mesh=ImmediateMesh.new()
    obj.mesh=mesh
    obj.material_override=glow(color)
    for r in [radius,radius*.92]:
        mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
        for j in 65:
            var ray=Vector3.FORWARD.rotated(Vector3.UP,TAU*j/64)
            mesh.surface_add_vertex(ray*r)
            mesh.surface_add_vertex(ray*(r-(.33 if j%4==0 else .049)))
        mesh.surface_end()
    add_child(obj)
    obj.position=center
    obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return obj
