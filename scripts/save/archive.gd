class_name Archive
extends RefCounted

const VERSION := 2
var base: String

func _init(folder := "user://") -> void:
	base = folder

func path(slot: int) -> String:
	return base.path_join("vigia_%d.dat" % slot)

# Só variantes básicas. Não desserializar objetos executáveis.
func _read(file: String) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var f := FileAccess.open(file,FileAccess.READ)
	if f == null or f.get_length() < 40 or f.get_length() > 524288:
		return {}
	var sum := f.get_buffer(32)
	var bytes := f.get_buffer(f.get_length()-32)
	if _checksum(bytes) != sum:
		return {}
	var data: Variant = bytes_to_var(bytes)
	if not data is Dictionary or not data.get("version") is int:
		return {}
	if data.version > VERSION:
		return {"future":true}
	if data.version == 1:
		data["loot"] = []
		data.version = VERSION
	return data if valid(data) else {}

func valid(data: Dictionary) -> bool:
	if data.get("version") != VERSION or not data.get("bag") is Dictionary or not Bag.new().restore(data.bag):
		return false
	if not data.get("pos") is Vector3 or not data.pos.is_finite():
		return false
	var limit := Vector3(65,45,64) if data.get("area") == "salfrio-v2" else Vector3(30,10,46)
	if absf(data.pos.x)>limit.x or absf(data.pos.y)>limit.y or absf(data.pos.z)>limit.z:
		return false
	if not data.get("hp") is int or data.hp < 1 or data.hp > 100 or not data.get("quest") in [0,1,2,3]:
		return false
	if not data.get("loot") is Array or not data.get("dead") is Array or not data.get("time") is String:
		return false
	for id: Variant in data.loot + data.dead:
		if not id is int or id < 0 or id > 64:
			return false
	return true

func _checksum(bytes: PackedByteArray) -> PackedByteArray:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish()

func load_slot(slot: int) -> Dictionary:
	var p := path(slot)
	for suffix: String in ["",".tmp",".bak"]:
		var result := _read(p+suffix)
		if not result.is_empty():
			return result
	return {}

func store(slot: int, data: Dictionary) -> bool:
	if slot < 0 or slot > 2 or not valid(data):
		return false
	var p := path(slot)
	var previous := _read(p)
	if previous.has("future") or load_slot(slot).has("future"):
		return false
	var bytes := var_to_bytes(data)
	var f := FileAccess.open(p+".tmp",FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(_checksum(bytes))
	f.store_buffer(bytes)
	f.flush()
	f.close()
	if not valid(_read(p+".tmp")):
		return false
	if not previous.is_empty():
		if DirAccess.copy_absolute(p,p+".bak") != OK or not valid(_read(p+".bak")):
			return false
	return DirAccess.rename_absolute(p+".tmp",p) == OK
