class_name SettlementCollision
extends Node3D

# Lotes independentes mantêm a área da fase ampla e as formas próximas compactas.
const CHUNK := 11.0
var sectors: Dictionary[Vector2i, StaticBody3D] = {}
var shapes: Dictionary[Vector3, BoxShape3D] = {}

func install(plan: Dictionary) -> void:
	for row: Array in plan.boxes:
		var p := Valley.vector(row)
		var size := Vector3(row[3],row[4],row[5])
		var basis := Basis(Vector3.UP,row[6]) * Basis(Vector3.RIGHT,row[7])
		if row.size() >= 10:
			basis = basis * Basis(Vector3.BACK,-float(row[9]))
		add_box(p,size,basis,row[8])
	var triangles: Dictionary[Vector2i,PackedVector3Array] = {}
	for face: Array in plan.roofs:
		var a := Valley.vector(face[0])
		var b := Valley.vector(face[1])
		var c := Valley.vector(face[2])
		var d := Valley.vector(face[3])
		var key := sector_key((a+b+c+d)*.25)
		if not triangles.has(key):
			triangles[key] = PackedVector3Array()
		triangles[key].append_array(PackedVector3Array([a,b,c,a,c,d]))
	for key: Vector2i in triangles:
		var body := body_at(key)
		var collision := CollisionShape3D.new()
		var geometry := ConcavePolygonShape3D.new()
		var faces: PackedVector3Array = triangles[key]
		for i: int in faces.size():
			faces[i] -= body.position
		geometry.set_faces(faces)
		geometry.backface_collision = true
		collision.shape = geometry
		body.add_child(collision)

func sector_key(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x/CHUNK),floori(p.z/CHUNK))

func body_at(key: Vector2i) -> StaticBody3D:
	if not sectors.has(key):
		var sector := StaticBody3D.new()
		sector.name = "Solidos_%s_%s" % [key.x,key.y]
		sector.position = Vector3(key.x*CHUNK,0,key.y*CHUNK)
		add_child(sector)
		sectors[key] = sector
	return sectors[key]

func add_box(p: Vector3, size: Vector3, rot: Basis = Basis.IDENTITY, category := "Troncos") -> void:
	var sector := body_at(sector_key(p))
	if not shapes.has(size):
		var box := BoxShape3D.new()
		box.size = size
		shapes[size] = box
	var collision := CollisionShape3D.new()
	collision.shape = shapes[size]
	collision.name = category
	collision.set_meta("category",category)
	collision.transform = Transform3D(rot,p-sector.position)
	sector.add_child(collision)
