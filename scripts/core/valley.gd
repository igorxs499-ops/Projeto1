class_name Valley
extends Node3D

const BASE := "res://assets/environments/salfrio/"
const FLORA := "res://assets/vegetation/salfrio/"
const SKY := preload("res://assets/textures/qwantani_dawn_puresky_2k.hdr")
const WATER := preload("res://assets/textures/snow_02_nor_gl_1k.jpg")
const WORLD_WIDTH := 169
const WORLD_DEPTH := 121
var env := Environment.new()
var sun := DirectionalLight3D.new()
var stream := ShaderMaterial.new()
var snow := CPUParticles3D.new()
var lamps: Array[OmniLight3D] = []
var grass_batches: Array[MultiMeshInstance3D] = []
var shrub_batches: Array[MultiMeshInstance3D] = []
var pine_batches: Array[MultiMeshInstance3D] = []
var solids := StaticBody3D.new()
var soil := Trampling.new()
var terrain := ShaderMaterial.new()
var grass := ShaderMaterial.new()
var shrubs := ShaderMaterial.new()
var plan: Dictionary
var heights: PackedFloat32Array

func _ready() -> void:
	plan = JSON.parse_string(FileAccess.get_file_as_string(BASE+"implantacao.json"))
	heights = FileAccess.get_file_as_bytes(BASE+"relevo.bin").to_float32_array()
	add_child(solids)
	_light()
	_land()
	_buildings()
	_forest()
	_weather()

func landmark(key: String) -> Vector3:
	return vector(plan[key])

static func vector(row: Array) -> Vector3:
	return Vector3(row[0],row[1],row[2])

func foot_height(x: float, z: float) -> float:
	var p := Vector2(x+84,-z+42).clamp(Vector2.ZERO,Vector2(167.999,119.999))
	var cell := Vector2i(p)
	var fx := p.x-cell.x
	var fy := p.y-cell.y
	var index := cell.y*WORLD_WIDTH+cell.x
	return lerpf(lerpf(heights[index],heights[index+1],fx),lerpf(heights[index+WORLD_WIDTH],heights[index+WORLD_WIDTH+1],fx),fy)

func _light() -> void:
	var we := WorldEnvironment.new()
	env.background_mode = Environment.BG_SKY
	var pano := PanoramaSkyMaterial.new()
	pano.panorama = SKY
	env.sky = Sky.new()
	env.sky.sky_material = pano
	env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky_rotation.y = .27
	env.background_energy_multiplier = .51
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b9c4cc")
	env.ambient_light_energy = .56
	env.ambient_light_sky_contribution = .04
	env.fog_enabled = true
	env.fog_light_color = Color("a0afb1")
	env.fog_light_energy = .74
	env.fog_density = .0057
	env.fog_sky_affect = .16
	env.fog_sun_scatter = .09
	we.environment = env
	add_child(we)
	sun.rotation_degrees = Vector3(-29,128,0)
	sun.light_color = Color("ffdfae")
	sun.light_energy = 1.32
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias = .035
	add_child(sun)

func _load_scene(path: String) -> Node3D:
	var scene := load(path) as PackedScene
	var instance := scene.instantiate() as Node3D
	add_child(instance)
	return instance

func _land() -> void:
	terrain.shader = preload("res://shaders/solo_salfrio.gdshader")
	for pair: Array in [["turf","turf-cor.jpg"],["clay","soil-cor.jpg"],["turf_normal","turf-normal.jpg"],["clay_normal","soil-normal.jpg"]]:
		terrain.set_shader_parameter(pair[0],load(BASE+pair[1]))
	soil.configure(terrain)
	var fine := terrain.duplicate() as ShaderMaterial
	fine.set_shader_parameter("deform",true)
	var land := _load_scene(BASE+"Terreno.glb")
	for piece: MeshInstance3D in land.find_children("*","MeshInstance3D"):
		piece.material_override = fine if piece.name.begins_with("SoloFino") else terrain
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var physics_heights := PackedFloat32Array()
	physics_heights.resize(heights.size())
	for row: int in WORLD_DEPTH:
		for column: int in WORLD_WIDTH:
			physics_heights[row*WORLD_WIDTH+column] = heights[(WORLD_DEPTH-1-row)*WORLD_WIDTH+column]
	var field := HeightMapShape3D.new()
	field.map_width = WORLD_WIDTH
	field.map_depth = WORLD_DEPTH
	field.map_data = physics_heights
	var collider := CollisionShape3D.new()
	collider.shape = field
	collider.position.z = -18.0
	solids.add_child(collider)
	_load_scene(BASE+"Relevo.glb")
	var plane := PlaneMesh.new()
	plane.size = Vector2(1060,380)
	var water := MeshInstance3D.new()
	water.mesh = plane
	water.position = Vector3(0,.25,170)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stream.shader = preload("res://shaders/fiorde_salfrio.gdshader")
	stream.set_shader_parameter("wave",WATER)
	water.material_override = stream
	add_child(water)
	for side: int in [-1,1]:
		solid(Vector3(side*65,5,-12),Vector3(1,40,130))
	solid(Vector3(0,5,-63),Vector3(132,40,1))
	solid(Vector3(0,4,41),Vector3(132,32,1))

func solid(pos: Vector3, size: Vector3, yaw := 0.0, pitch := 0.0) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var body := CollisionShape3D.new()
	body.shape = shape
	body.position = pos
	body.rotation = Vector3(pitch,yaw,0.0)
	solids.add_child(body)

func _buildings() -> void:
	for name_part: String in ["Casas","Praca","Cais"]:
		_load_scene(BASE+name_part+".glb")
	for row: Array in plan.collisions:
		solid(vector(row),Vector3(row[3],row[4],row[5]),row[6],row[7] if row.size()>7 else 0.0)
	for row: Array in plan.lights:
		var flame := OmniLight3D.new()
		flame.position = vector(row)
		flame.light_color = Color(row[4][0],row[4][1],row[4][2])
		flame.light_energy = clampf(row[3]/125.0,.5,2.0)
		flame.omni_range = clampf(row[3]/53.0,3.0,6.4)
		add_child(flame)
		lamps.append(flame)

func _leaf_material(material: ShaderMaterial, is_grass: bool) -> void:
	material.shader = preload("res://shaders/folhagem_salfrio.gdshader")
	material.set_shader_parameter("grass",is_grass)
	material.set_shader_parameter("veins",load(FLORA+"Folhagem-cor.png"))
	material.set_shader_parameter("rough_map",load(FLORA+"Folhagem-rugosidade.png"))
	soil.configure(material)

func _forest() -> void:
	_leaf_material(grass,true)
	_leaf_material(shrubs,false)
	_plant(FLORA+"Gramineas-de-Salfrio.glb",plan.grass,grass,grass_batches,12.0,false)
	_plant(FLORA+"Arbustos-de-Salfrio.glb",plan.shrubs,shrubs,shrub_batches,24.0,false)
	_plant(FLORA+"Pinheiros-de-Salfrio.glb",plan.pine,null,pine_batches,45.0,true)
	for row: Array in plan.pine:
		var p := Vector3(row[1],row[2],row[3])
		if absf(p.x)<62.0 and p.z>-63.0:
			solid(p+Vector3.UP*1.5,Vector3(.4,3,.4)*float(row[5]))

func _plant(path: String, locations: Array, material: Material, output: Array[MultiMeshInstance3D], chunk: float, pines: bool) -> void:
	var scene := load(path) as PackedScene
	var atlas := scene.instantiate() as Node3D
	var meshes := {}
	for part: MeshInstance3D in atlas.find_children("*","MeshInstance3D",true,false):
		var code := String(part.get_parent().name).left(4) if pines else String(part.name).get_slice(".",0).get_slice("_",0)
		if not meshes.has(code):
			meshes[code] = []
		meshes[code].append(part.mesh)
	atlas.free()
	var groups := {}
	for row: Array in locations:
		var point := Vector3(row[1],row[2],row[3])
		var code: String = row[0]
		var key := "%s/%d/%d" % [code,floori(point.x/chunk),floori(point.z/chunk)]
		if not groups.has(key):
			groups[key] = []
		var scale := Vector3.ONE*float(row[5])
		groups[key].append(Transform3D(Basis(Vector3.UP,float(row[4])).scaled(scale),point))
	for key: String in groups:
		var code := key.get_slice("/",0)
		for mesh: Mesh in meshes.get(code,[]):
			var node := MultiMeshInstance3D.new()
			node.multimesh = MultiMesh.new()
			node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
			node.multimesh.mesh = mesh
			var transforms: Array = groups[key]
			node.multimesh.instance_count = transforms.size()
			for i: int in transforms.size():
				node.multimesh.set_instance_transform(i,transforms[i])
			node.material_override = material
			node.lod_bias = .63 if pines else 1.4
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if pines else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(node)
			output.append(node)
	assert(output.size()>0,"Biblioteca de vegetação sem malhas para "+path)

func _weather() -> void:
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(10,4,12)
	snow.direction = Vector3(.55,-1,.12)
	snow.gravity = Vector3(.08,-.15,0)
	snow.initial_velocity_min = .55
	snow.initial_velocity_max = 1.25
	snow.lifetime = 7
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var quad := QuadMesh.new()
	quad.size = Vector2(.018,.026)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("bdc3b1")
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	quad.material = mat
	snow.mesh = quad
	add_child(snow)

func walk(from: Vector3, to: Vector3, grounded: bool) -> void:
	soil.update_walk(from,to,grounded)
	grass.set_shader_parameter("walker",Vector2(to.x,to.z) if grounded else Vector2(200,200))
	snow.position = to+Vector3(0,5,-2)

func quality(q: Quality) -> void:
	get_viewport().mesh_lod_threshold = [2.7,1.9,1.3,1.0,.85,.7][q.index]
	sun.shadow_enabled = q.choices[2] != 0
	sun.directional_shadow_max_distance = [12,20,38,65][q.choices[2]]
	for i: int in lamps.size():
		lamps[i].visible = i < int(q.get_value(8))
	for batch: MultiMeshInstance3D in grass_batches:
		batch.multimesh.visible_instance_count = ceili(batch.multimesh.instance_count*float(q.get_value(4))*.01)
		batch.visibility_range_end = lerpf(17.0,44.0,float(q.get_value(4))*.01)
	for batch: MultiMeshInstance3D in shrub_batches:
		batch.visibility_range_end = lerpf(31.0,77.0,float(q.get_value(4))*.01)
	for batch: MultiMeshInstance3D in pine_batches:
		batch.visibility_range_end = maxf(65.0,q.get_value(3))
		batch.lod_bias = [.28,.46,.63,.78,.92,1.10][q.index]
	snow.amount = maxi(1,roundi(float(q.get_value(5))*.18))
	snow.emitting = q.choices[5] > 0
	snow.visible = snow.emitting
	stream.set_shader_parameter("level",q.choices[7])
	stream.set_shader_parameter("reflection",q.choices[6]>0)
	env.tonemap_mode = [Environment.TONE_MAPPER_LINEAR,Environment.TONE_MAPPER_FILMIC,Environment.TONE_MAPPER_ACES][q.choices[10]]
