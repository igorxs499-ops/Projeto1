class_name Valley
extends Node3D

const HOUSE := preload("res://assets/environments/casa.glb")
const TREE := [preload("res://assets/vegetation/abeto0.glb"),preload("res://assets/vegetation/abeto1.glb")]
const ROCK := [preload("res://assets/environments/xisto0.glb"),preload("res://assets/environments/xisto1.glb"),preload("res://assets/environments/xisto2.glb")]
const TRAIL := preload("res://assets/textures/rocky_trail_diff_1k.jpg")
const CLIFF := preload("res://assets/textures/aerial_rocks_02_diff_1k.jpg")
const FROST := preload("res://assets/textures/snow_02_diff_1k.jpg")
const BUMP := preload("res://assets/textures/rocky_trail_nor_gl_1k.jpg")
const SKY := preload("res://assets/textures/qwantani_dawn_puresky_2k.hdr")
const WOOD := preload("res://assets/textures/weathered_planks_diff_1k.jpg")
const WATER := preload("res://assets/textures/snow_02_nor_gl_1k.jpg")
var env := Environment.new()
var sun := DirectionalLight3D.new()
var stream := ShaderMaterial.new()
var snow := CPUParticles3D.new()
var lamps: Array[OmniLight3D] = []
var trees: Array[MultiMeshInstance3D] = []
var rng := RandomNumberGenerator.new()
var noise := FastNoiseLite.new()
var shale := ShaderMaterial.new()
var timber := StandardMaterial3D.new()
var area := StaticBody3D.new()

func _ready() -> void:
	rng.seed = 1417
	noise.seed = 10
	noise.frequency = .026
	noise.fractal_octaves = 5
	add_child(area)
	_light()
	timber.albedo_texture = WOOD
	timber.albedo_color = Color("806055")
	timber.uv1_scale = Vector3(1.4,1.4,1.4)
	shale.shader = preload("res://shaders/degelo.gdshader")
	for pair: Array in [["dirt",TRAIL],["stone",CLIFF],["snow",FROST],["grit",BUMP],["cliff",true]]:
		shale.set_shader_parameter(pair[0],pair[1])
	_land()
	_settlement()
	_forest()
	_weather()

func _light() -> void:
	var we := WorldEnvironment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var panorama := PanoramaSkyMaterial.new()
	panorama.panorama = SKY
	env.sky.sky_material = panorama
	env.sky.radiance_size = Sky.RADIANCE_SIZE_128
	env.sky_rotation.y = 0.27
	env.background_energy_multiplier = .21
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8ba2c4")
	env.ambient_light_energy = .54
	env.ambient_light_sky_contribution = 0.0
	env.fog_enabled = true
	env.fog_light_color = Color("758ba0")
	env.fog_light_energy = .85
	env.fog_density = .012
	env.fog_sky_affect = .09
	env.fog_sun_scatter = .09
	we.environment = env
	add_child(we)
	sun.rotation_degrees = Vector3(-17,128,0)
	sun.light_color = Color("ffcb8e")
	sun.light_energy = .86
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_bias = .06
	add_child(sun)

func _mesh(mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = pos
	add_child(node)
	return node

func solid(pos: Vector3, size: Vector3, angle := 0.0) -> CollisionShape3D:
	var shape := BoxShape3D.new()
	shape.size = size
	var body := CollisionShape3D.new()
	body.shape = shape
	body.position = pos
	body.rotation.y = angle
	area.add_child(body)
	return body

func _box(pos: Vector3, size: Vector3, yaw := 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var board := _mesh(mesh,timber,pos)
	board.rotation.y = yaw

func _land() -> void:
	var ground := shale.duplicate() as ShaderMaterial
	ground.set_shader_parameter("cliff",false)
	for pair: Vector2 in [Vector2(-12,-55),Vector2(-4,48)]:
		var p := PlaneMesh.new()
		p.size = Vector2(72,absf(pair.y-pair.x))
		var z := (pair.y+pair.x)*.5
		_mesh(p,ground,Vector3(0,0,z))
		solid(Vector3(0,-1,z),Vector3(72,2,p.size.y))
	for s: int in [-1,1]:
		solid(Vector3(22*s,2,0),Vector3(1,12,90))
		solid(Vector3(0,2,39*s),Vector3(50,12,1))
		solid(Vector3(13*s,1,-8),Vector3(22,7,7.9))
		for j: int in 8:
			var pos := Vector3(s*2.05,.28,-11.9+j*1.11)
			_box(pos,Vector3(.22,1.41,.22))
		_box(Vector3(s*2.05,.86,-8),Vector3(.17,.17,8.6))
	for j: int in 23:
		_box(Vector3(0,-.06,j*.392-12.31),Vector3(4.35+rng.randf_range(0,.14),.225,.382),rng.randf_range(-.006,.006))
	solid(Vector3(0,-.1,-8),Vector3(4.12,.3,9.2))
	var water := PlaneMesh.new()
	water.size = Vector2(76,8.1)
	stream.shader = preload("res://shaders/vau.gdshader")
	stream.set_shader_parameter("wave",WATER)
	_mesh(water,stream,Vector3(0,-.18,-8))
	# Faixa glacial contínua com desníveis e picos marcados à mão.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 252
	var rings := 32
	for row: int in rings+1:
		var t := float(row)/rings
		for j: int in steps+1:
			var a := TAU*(j%steps)/steps
			var ray := Vector2(sin(a),-cos(a))
			var near := 29.0+16.0*pow(absf(cos(a)),6)
			var distance := near+105*t
			var xz := ray*distance
			var n := noise.get_noise_2d(xz.x,xz.y)
			var peak := 15.0+31.0*pow(absf(sin(a*3.0+.24)),3)+18.0*pow(absf(cos(a*7.0+.2)),6)
			var y := -4.0+pow(t,.64)*(peak+n*26)+n*t*9
			surface.set_uv(xz*.03)
			surface.add_vertex(Vector3(xz.x,y,xz.y))
	for i: int in rings:
		for j: int in steps:
			var k := i*(steps+1)+j
			for idx: int in [k,k+1,k+steps+1,k+1,k+steps+2,k+steps+1]:
				surface.add_index(idx)
	surface.generate_normals()
	surface.generate_tangents()
	_mesh(surface.commit(),shale,Vector3.ZERO)

func lamp(pos: Vector3, tint: Color, energy: float, reach: float) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = tint
	l.light_energy = energy
	l.omni_range = reach
	add_child(l)
	lamps.append(l)

func _settlement() -> void:
	for p: Vector3 in [Vector3(-9,0,0),Vector3(11,0,5),Vector3(-12,0,21),Vector3(12,0,26)]:
		var h: Node3D = HOUSE.instantiate()
		h.position = p
		var angle := -.29*signf(p.x)
		h.rotation.y = angle
		add_child(h)
		solid(p+Vector3.UP*1.6,Vector3(6.85,3.5,12.45),angle)
		lamp(p+Vector3(0,1.5,6.55).rotated(Vector3.UP,angle),Color("ff8335"),2.1,5.1)
	for x: int in [-1,1]:
		lamp(Vector3(x*2,1.3,-4),Color("ff8d40"),2.3,4)
		_box(Vector3(x*2,1.06,-4),Vector3(.16,1.06,.16))
		var fire: Node3D = preload("res://assets/environments/braseiro.glb").instantiate()
		fire.position = Vector3(x*2,1.64,-4)
		add_child(fire)

func _source(scene: PackedScene) -> Mesh:
	var part: Node3D = scene.instantiate()
	var mesh: Mesh = part.find_children("*","MeshInstance3D")[0].mesh
	part.free()
	return mesh

func _batch(mesh: Mesh, transforms: Array[Transform3D], rock := false) -> void:
	if transforms.is_empty():
		return
	var inst := MultiMeshInstance3D.new()
	inst.multimesh = MultiMesh.new()
	inst.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	inst.multimesh.mesh = mesh
	inst.multimesh.instance_count = transforms.size()
	for i: int in transforms.size():
		inst.multimesh.set_instance_transform(i,transforms[i])
	if rock:
		inst.material_override = shale
	else:
		trees.append(inst)
	add_child(inst)

func _forest() -> void:
	for side: int in [-1,1]:
		for zone: int in 5:
			for type: int in 2:
				var group: Array[Transform3D] = []
				var trunks := {}
				for j: int in 13:
					var z := -48+zone*18+rng.randf_range(0,18)
					var x := rng.randf_range(6 if z < -13 or z > 31 else 16,35)*side
					if absf(z+8)<4.5:
						continue
					var s := rng.randf_range(.59,1.58)
					group.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(s,s,s)),Vector3(x,0,z)))
					if absf(x)<21 and absf(z)<39:
						trunks[group.size()-1] = solid(Vector3(x,1,z),Vector3(.4,3,.4))
				_batch(_source(TREE[type]),group)
				if not group.is_empty():
					trees.back().set_meta("trunks",trunks)
	# Pedras dispostas como o casco de uma embarcação funerária.
	var hull: Array[Transform3D] = []
	for side: int in [-1,1]:
		for i: int in 10:
			var t := (i+1)*PI/11.0
			var p := Vector3(5.4*sin(t)*side,.43,-28+7.5*cos(t))
			var basis := Basis(Vector3.UP,t).scaled(Vector3(.66,1.4+absf(cos(t))*.6,.61))
			hull.append(Transform3D(basis,p))
			solid(p,Vector3(1,3,1))
	_batch(_source(ROCK[2]),hull,true)
	for type: int in 3:
		var group: Array[Transform3D] = []
		for j: int in 144:
			var z := rng.randf_range(-43,41)
			var x := rng.randf_range(21,35)*(-1 if j%2 else 1)
			var s := rng.randf_range(1.4,6.1)
			if j%3 == 0:
				z = [-4,-12][j%2]+rng.randf_range(-.6,.6)
				x = rng.randf_range(2.9,20)*(-1 if j%4<2 else 1)
				s = rng.randf_range(.26,1.05)
			elif j%3 == 1:
				x = rng.randf_range(2.35,5.52)*(-1 if j%2 else 1)
				s = rng.randf_range(.07,.38)
				if absf(z+8)<4:
					continue
			var v := Vector3(s,s*rng.randf_range(.66,1.85),s)
			group.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(v),Vector3(x,-s*.24,z)))
		_batch(_source(ROCK[type]),group,true)

func _weather() -> void:
	snow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	snow.emission_box_extents = Vector3(10,4,12)
	snow.direction = Vector3(.55,-1,.12)
	snow.gravity = Vector3(.08,-.15,0)
	snow.initial_velocity_min = .55
	snow.initial_velocity_max = 1.25
	snow.lifetime = 7
	snow.preprocess = 5.0
	snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var quad := QuadMesh.new()
	quad.size = Vector2(.026,.036)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	quad.material = mat
	snow.mesh = quad
	add_child(snow)

func quality(q: Quality) -> void:
	sun.shadow_enabled = q.choices[2] != 0
	sun.directional_shadow_max_distance = [12,20,38,65][q.choices[2]]
	for i: int in lamps.size():
		lamps[i].visible = i < int(q.get_value(8))
	for tree: MultiMeshInstance3D in trees:
		tree.multimesh.visible_instance_count = ceili(tree.multimesh.instance_count * int(q.get_value(4))*.01)
		tree.visibility_range_end = q.get_value(3)
		var trunks: Dictionary = tree.get_meta("trunks",{})
		for k: int in trunks:
			trunks[k].set_deferred("disabled",k>=tree.multimesh.visible_instance_count)
	if snow.amount != maxi(1,q.get_value(5)):
		snow.amount = maxi(1,q.get_value(5))
	snow.emitting = q.choices[5] > 0
	snow.visible = snow.emitting
	stream.set_shader_parameter("level",q.choices[7])
	stream.set_shader_parameter("reflection",q.choices[6]>0)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY if q.choices[6]>0 else Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = [Environment.TONE_MAPPER_LINEAR,Environment.TONE_MAPPER_FILMIC,Environment.TONE_MAPPER_ACES][q.choices[10]]
