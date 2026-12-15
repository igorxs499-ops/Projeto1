extends MeshInstance3D
## O mesmo limite físico controla o alcance visual e o ponto de impacto.
const RADIUS := 0.13
const RANGE := 12.5
var owner_boss
var hero
var direction: Vector3
var age := 0.0
var did_damage := false
var impact: Vector3
var contact := false
var cast_end: Vector3
var tracer := SphereShape3D.new()
var cylinder := CylinderMesh.new()
var damage := 0.0
var active_ray := true
var impact_marker := MeshInstance3D.new()

func begin(source, target, ray: Vector3, power: float) -> void:
    owner_boss=source
    hero=target
    direction=ray.normalized()
    damage=power
    tracer.radius=RADIUS
    cylinder.top_radius=RADIUS
    cylinder.bottom_radius=RADIUS*.63
    cylinder.radial_segments=8
    cylinder.rings=1
    mesh=cylinder
    cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var mat := StandardMaterial3D.new()
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color=Color("#91e32f")
    mat.emission_enabled=true
    mat.emission=Color("#61ce1b")
    mat.roughness=.8
    material_override=mat
    var sphere := SphereMesh.new()
    sphere.radial_segments=10
    sphere.rings=4
    sphere.radius=.106
    sphere.height=.212
    impact_marker.mesh=sphere
    impact_marker.material_override=mat
    impact_marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(impact_marker)
    impact_marker.hide()

func advance(dt: float) -> void:
    if not is_instance_valid(owner_boss) or owner_boss.hp<=0 or owner_boss.state=="stun":
        active_ray=false
        queue_free()
        return
    age+=dt
    if age>=.52:
        active_ray=false
        queue_free()
        return
    trace(owner_boss.mouth(),get_world_3d().direct_space_state)

func trace(origin: Vector3, space: PhysicsDirectSpaceState3D) -> void:
    var travel := direction*RANGE
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape=tracer
    query.transform=Transform3D(Basis.IDENTITY,origin)
    query.motion=travel
    query.collision_mask=3
    query.margin=.008
    query.exclude=[owner_boss.get_rid()]
    var overlaps := space.intersect_shape(query,1)
    var fraction := 0.0
    if overlaps.is_empty():
        var limits := space.cast_motion(query)
        fraction=limits[0] if not limits.is_empty() else 0.0
    contact=fraction<.9999
    var length := RANGE*fraction
    cast_end=origin+direction*length
    visible=length>.1
    if visible:
        # O raio mantém a espessura inteiramente aquém da superfície.
        cylinder.height=length
        global_transform=Transform3D(Basis(Quaternion(Vector3.UP,direction)),origin+direction*(length*.5))
    if contact:
        # Identifica o corpo na primeira seção em sobreposição. O marcador permanece do lado livre.
        query.transform.origin=cast_end+direction*.045
        query.motion=Vector3.ZERO
        var hit := space.get_rest_info(query)
        var at := Vector3(hit.get("point",cast_end))
        var normal := Vector3(hit.get("normal",-direction))
        impact=at+normal*(RADIUS+.014)
        impact_marker.global_position=impact
        impact_marker.visible=visible and not hit.is_empty()
        if not did_damage and hero and hit.get("collider_id",0)==hero.get_instance_id():
            did_damage=true
            hero.receive(owner_boss,damage,37)
    else:
        impact_marker.hide()
        impact=cast_end
