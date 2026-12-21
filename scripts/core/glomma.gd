extends Node3D

const ROUTE := preload("res://scripts/core/glomma_route.gd").POINTS
const START := 4.0
const DOCK := Vector2(4.25, 32.0)

var end_index := float(ROUTE.size() - 12)
var surface := ShaderMaterial.new()
var progress := START
var moving := true
var yaw := 0.0
var pitch := 0.0
var camera := Camera3D.new()

func _ready() -> void:
	name = "Glomma"
	surface.shader = preload("res://shaders/fiorde_salfrio.gdshader")
	surface.set_shader_parameter("wave", preload("res://assets/environments/glomma/ondulacao.png"))
	surface.set_shader_parameter("bed", preload("res://assets/environments/salfrio/stone-cor.jpg"))
	var banks := ShaderMaterial.new()
	banks.shader = preload("res://shaders/margem_glomma.gdshader")
	banks.set_shader_parameter("rock", preload("res://assets/environments/salfrio/stone-cor.jpg"))
	banks.set_shader_parameter("turf", preload("res://assets/environments/salfrio/turf-cor.jpg"))
	var woods := ShaderMaterial.new()
	woods.shader = preload("res://shaders/mata_glomma.gdshader")
	woods.set_shader_parameter("crown", preload("res://assets/environments/glomma/copa.png"))
	var model := preload("res://assets/environments/glomma/Glomma.glb").instantiate()
	add_child(model)
	for patch: MeshInstance3D in model.find_children("*", "MeshInstance3D"):
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if patch.name.begins_with("Agua"):
			patch.material_override = surface
		elif patch.name.begins_with("Fundo"):
			# A profundidade já foi gravada por vértice na superfície opaca.
			patch.visible = false
		elif patch.name.begins_with("Mata"):
			patch.material_override = woods
			patch.extra_cull_margin = 6.0
		else:
			patch.material_override = banks
	camera.fov = 62
	camera.far = 360
	add_child(camera)

func can_view(point: Vector3) -> bool:
	return point.y > .6 and absf(point.x - DOCK.x) < 1.8 and absf(point.z - DOCK.y) < 7.0

func begin() -> void:
	progress = START
	moving = true
	yaw = 0.0
	pitch = 0.0
	travel(0.0)
	camera.current = true

func _point(index: float) -> Vector2:
	var i := floori(index)
	var a: Vector2 = ROUTE[i]
	return a.lerp(ROUTE[i + 1], index - i)

func travel(dt: float) -> void:
	if moving:
		progress = minf(end_index, progress + dt * 2.2)
		if progress == end_index:
			moving = false
	var here := _point(progress)
	var ahead := _point(progress + 6.0)
	var elevation := 6.0 + 3.4 * sin(progress * .047)
	camera.position = Vector3(here.x, elevation, here.y)
	camera.look_at(Vector3(ahead.x, -1.5, ahead.y))
	camera.rotate_y(yaw)
	camera.rotate_object_local(Vector3.RIGHT, pitch)

func seek(delta: float) -> void:
	progress = clampf(progress + delta, START, end_index)
	travel(0.0)

func toggle() -> void:
	if progress >= end_index:
		progress = START
		moving = true
	else:
		moving = not moving

func look(delta: Vector2) -> void:
	yaw -= delta.x * .004
	pitch = clampf(pitch - delta.y * .003, -.72, .43)
