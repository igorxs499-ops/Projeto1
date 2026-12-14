extends Camera3D
var yaw=0.0
var pitch=-.155
var boom=4.05
var shake=0.0
var focus=Vector3.ZERO
func align(hero):
    focus=hero.position+Vector3.UP*1.71
    fov=60.0
    near=.08
    far=126
func update(g,dt):
    var p=g.hero
    if g.locked and (g.locked.hp<=0 or p.position.distance_to(g.locked.position)>19 or not p.sight(g.locked.position)):
        g.locked=null
    if g.locked:
        var vec=g.locked.position-p.position
        yaw=lerp_angle(yaw,atan2(-vec.x,-vec.z),minf(1,dt*9))
        pitch=lerpf(pitch,-.219,minf(1,dt*4))
    else:
        yaw-=g.controls.turn.x*g.record.options.sense
        pitch=clampf(pitch-g.controls.turn.y*g.record.options.sense,-.97,.48)
    rotation=Vector3(pitch,yaw,0)
    var goal=p.position+Vector3.UP*1.68
    focus=focus.lerp(goal,1-exp(-16*dt))
    var target=focus+basis.z*4.05+basis.x*.39
    var q=PhysicsRayQueryParameters3D.create(focus,target,1)
    var hit=get_world_3d().direct_space_state.intersect_ray(q)
    var limit=maxf(.48,focus.distance_to(hit.position)-.31) if hit else 4.07
    boom=minf(limit,lerpf(boom,limit,dt*6))
    shake=maxf(0,shake-dt*.52)
    position=focus+focus.direction_to(target)*boom+Vector3(randf_range(-shake,shake),randf_range(-shake,shake),0)
    p.art.visible=boom>.82
