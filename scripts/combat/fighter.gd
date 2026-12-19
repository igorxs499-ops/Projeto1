class_name Fighter
extends CharacterBody3D

const FIGURE := preload("res://assets/characters/vigia.glb")
var rig: Node3D
var axe: Node3D
var shield: Node3D
var hp := 100
var phase := 0.0
var breath := 0.0
var strike := 0.0
var length := .63
var hurt := 0.0
var blocked := false
var heavy := false
var hit_sent := false
var sound: Sound
var joints := {}

func build(audio: Sound, tint := Color.WHITE, size := 1.0, fitted := false) -> void:
	sound = audio
	collision_layer = 2
	collision_mask = 3
	floor_snap_length = .32
	var body := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.84 * size
	capsule.radius = .355 * size
	body.shape = capsule
	body.position.y = capsule.height*.5
	add_child(body)
	rig = FIGURE.instantiate()
	rig.scale = Vector3.ONE*size
	add_child(rig)
	for joint: Node3D in rig.find_children("*","Node3D"):
		joints[joint.name] = joint
		if joint is MeshInstance3D:
			for i: int in joint.mesh.get_surface_count():
				var m: StandardMaterial3D = joint.mesh.surface_get_material(i).duplicate()
				m.cull_mode = BaseMaterial3D.CULL_DISABLED
				if tint != Color.WHITE and m.resource_name.begins_with("manto"):
					m.albedo_color = tint
				joint.set_surface_override_material(i,m)
	if fitted:
		axe = _mount(Bag.CATALOG.axe.model,joints.HandR,"MachadoEquipado",
			Vector3(-.022,.162,-.001),.78,PI*.5)
		shield = _mount(Bag.CATALOG.shield.model,joints.HandL,"EscudoEquipado",
			Vector3(0,0,-.061),.875,PI*.5)
	else:
		axe = preload("res://assets/weapons/machado.glb").instantiate()
		shield = preload("res://assets/armor/escudo.glb").instantiate()
		axe.name = "MachadoEquipado"
		shield.name = "EscudoEquipado"
		joints.HandR.add_child(axe)
		joints.HandL.add_child(shield)
	axe.rotation.x = .73

func _mount(scene: PackedScene, hand: Node3D, label: String,
		grip: Vector3, scale_factor: float, yaw: float) -> Node3D:
	var mount := Node3D.new()
	mount.name = label
	hand.add_child(mount)
	mount.position = Vector3(0,-.024,.012)
	var model := scene.instantiate() as Node3D
	var rotation_basis := Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale_factor)
	model.transform = Transform3D(rotation_basis,-(rotation_basis*grip))
	mount.add_child(model)
	return mount

func facing() -> Vector3:
	return rig.basis.z.normalized()

func start_attack(is_heavy: bool, duration: float) -> void:
	heavy = is_heavy
	hit_sent = false
	length = duration
	strike = length
	blocked = false

func active_hit() -> bool:
	if strike <= 0 or hit_sent or strike > length * .47:
		return false
	hit_sent = true
	sound.play_at("corte",position)
	return true

func reaches(target: Fighter, reach: float, arc: float) -> bool:
	var gap := target.position-position
	if gap.length() > reach or absf(gap.y) > 1.1 or facing().dot(gap.normalized()) < arc:
		return false
	var offset := Vector3.UP * 1.0
	var test := PhysicsRayQueryParameters3D.create(position+offset,target.position+offset,1)
	return get_world_3d().direct_space_state.intersect_ray(test).is_empty()

func stun(duration: float) -> void:
	hurt = duration
	strike = 0
	blocked = false
	sound.play_at("impacto",position)

func pose(dt: float, speed: float, dodging := false) -> void:
	breath += dt
	hurt = maxf(hurt-dt,0)
	strike = maxf(strike-dt,0)
	var moving := minf(speed*.35,1)
	var old := phase
	phase += dt*speed*2.68
	if is_on_floor() and floori(old/PI) != floori(phase/PI):
		sound.play_at("passo",position)
	var sway := sin(phase)*moving
	var p := 1.0-strike/length
	var wind := sin(PI*minf(p*1.38,1.0))
	var swing := sin(PI*clampf((p-.32)/.58,0,1))
	var lift := .009*sin(breath*2.45)+.038*moving*absf(cos(phase))
	joints.Body.position.y = .91+lift-(.28 if dodging else 0.0)
	joints.Body.rotation = Vector3(.07*moving+.29*swing-.27*minf(1,hurt*8)+(.64 if dodging else 0.0),.14*sway-.79*wind+1.28*swing,.044*sway)
	joints.Cape.rotation.x = .19*moving+.035*sin(breath*2)
	for side: String in ["L","R"]:
		var sign_side := 1 if side == "L" else -1
		var step := sway*sign_side
		var air := .0 if is_on_floor() else .48
		joints["Hip"+side].rotation.x = -.53*step-air-.21*moving
		joints["Knee"+side].rotation.x = air+.13+.62*maxf(0,-sign_side*cos(phase))*moving
		joints["Arm"+side].rotation.x = .34*step-.09
		joints["Elbow"+side].rotation.x = -.38-.24*moving
	joints.ArmR.rotation.x -= 1.34*wind+.39*swing
	joints.ArmR.rotation.z = -.13-.66*wind
	joints.ElbowR.rotation.x -= .83*wind-.51*swing
	axe.rotation.x = .78+.65*swing
	axe.rotation.z = .49-.35*wind
	shield.rotation.x = .10*sway
	joints.ArmL.rotation.z = .19
	joints.ArmL.rotation.y = 0.0
	if blocked:
		joints.ArmL.rotation.x = -.99
		joints.ArmL.rotation.y = -1.06
		joints.ElbowL.rotation.x = -.91
