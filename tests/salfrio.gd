extends SceneTree
var fail := 0
var count := 0
var game: Node3D
var hero: Hero

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		fail += 1
		print("FALHA: ",label)

func ray(a: Vector3,b: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(a,b,1)
	return root.world_3d.direct_space_state.intersect_ray(query)

func run() -> void:
	game = load("res://scenes/worlds/midgard.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	hero = game.hero
	await physics_frame
	await physics_frame
	var plan: Dictionary = game.valley.settlement_plan
	verify(plan.portals.size()==14,"14 aberturas de Salfrio")
	for row: Array in plan.portals:
		await walk_portal(row)
	for row: Array in plan.examples:
		var pt := Valley.vector(row[1])
		verify(not ray(pt+Vector3.UP*.82,pt-Vector3.UP*.24).is_empty(),"%s %s" % [row[0],pt])
	verify(game.valley.settlement.shapes.size()>50 and game.valley.settlement.sectors.size()>20,"Colisores dos setores")
	verify(hero.axe.get_parent() == hero.joints.HandR and hero.shield.get_parent() == hero.joints.HandL,"Equipamento ligado aos punhos")
	var axe_grip := Vector3(-.022,.162,-.001)
	var shield_grip := Vector3(0,0,-.061)
	var tool := hero.axe.get_child(0) as Node3D
	var cover := hero.shield.get_child(0) as Node3D
	for pose: String in ["anda","corre","golpe","defesa","esquiva","solta"]:
		hero.blocked = pose=="defesa"
		if pose=="golpe":
			hero.start_attack(false,.51)
		for i: int in 9:
			hero.pose(.016,6.1 if pose=="corre" else (3.75 if pose=="anda" else 0.0),pose=="esquiva")
			verify(tool.to_global(axe_grip).distance_to(hero.axe.global_position)<.001 and
				cover.to_global(shield_grip).distance_to(hero.shield.global_position)<.001,"Pivôs de equipamento · "+pose)
	verify(absf(hero.joints.ArmL.rotation.y)<.01,"Ombro volta da defesa")
	print("SALFRIO ",count," | FALHAS ",fail)
	quit(fail)

func walk_portal(row: Array) -> void:
	var start := Valley.vector(row[2])
	var stop := Valley.vector(row[3])
	var threshold := Valley.vector(row[4])
	var dir := Vector2(stop.x-threshold.x,stop.z-threshold.z).normalized()
	var surface := ray(start+Vector3.UP*.52,start+Vector3.DOWN*1.0)
	hero.position = start+Vector3.UP*.07
	if not surface.is_empty():
		hero.position.y = surface.position.y+.045
	hero.yaw = 0
	hero.velocity = Vector3.ZERO
	for i: int in 7:
		await physics_frame
		hero.walk(.016,Vector2.ZERO,{},false,false)
	var route: Array[Vector3] = []
	if row.size()>5:
		for point: Array in row[5]:
			route.append(Valley.vector(point))
	route.append(stop)
	for point: Vector3 in route:
		for i: int in 108:
			var delta := Vector2(point.x-hero.position.x,point.z-hero.position.z)
			if delta.length()<.16:
				break
			await physics_frame
			hero.walk(.016,delta.normalized(),{},false,false)
	var travel := Vector2(hero.position.x-threshold.x,hero.position.z-threshold.z).dot(dir)
	if travel<=.44:
		for i: int in hero.get_slide_collision_count():
			var impact := hero.get_slide_collision(i)
			var collider := impact.get_collider() as StaticBody3D
			if collider:
				var shape := impact.get_collider_shape() as CollisionShape3D
				print(row[0]," contato: ",shape.get_meta("category",shape.name)," @ ",shape.global_position," normal ",impact.get_normal())
	verify(travel>.44 and hero.position.y>threshold.y-.25,
		"%s/%s · travessia %.2f m, pé %s, soleira %s" % [row[0],row[1],travel,hero.position,threshold])
