class_name Bag
extends RefCounted

signal changed
const CAP := 24000
const MAX_ROWS := 32
const CATALOG := {
	"axe":preload("res://resources/axe.tres"), "shield":preload("res://resources/shield.tres"),
	"root":preload("res://resources/root.tres"), "ore":preload("res://resources/ore.tres"),
	"voice":preload("res://resources/voice.tres")
}
var _data := {"items":{}, "slots":{}, "coins":8, "next":1}

func snapshot() -> Dictionary:
	return _data.duplicate(true)

func stats() -> Vector2i:
	return Gear.stats(_data, CATALOG)

func weight(s: Dictionary) -> int:
	var sum := 0
	for item: Dictionary in s.items.values():
		sum += CATALOG[item.code].grams * item.qty
	return sum

func first(code: String) -> String:
	for uid: String in _data.items:
		if _data.items[uid].code == code:
			return uid
	return ""

func _valid(s: Dictionary) -> bool:
	if not s.get("items") is Dictionary or not s.get("slots") is Dictionary:
		return false
	if not s.get("coins") is int or not s.get("next") is int or s.coins < 0 or s.coins > 99999999 or s.next < 1 or s.next > 999999999 or s.items.size() > MAX_ROWS:
		return false
	for uid: Variant in s.items:
		var row: Variant = s.items[uid]
		if not row is Dictionary or not uid is String or not uid.is_valid_int() or uid != str(uid.to_int()) or uid.to_int() <= 0 or uid.to_int() >= s.next:
			return false
		if not CATALOG.has(row.get("code")) or not row.get("fav") is bool or not row.get("qty") is int:
			return false
		if row.qty < 1 or row.qty > CATALOG[row.code].max_stack:
			return false
	return Gear.valid(s.items,s.slots,CATALOG) and weight(s) <= CAP

func restore(s: Dictionary) -> bool:
	if not _valid(s):
		return false
	_data = s.duplicate(true)
	changed.emit()
	return true

func _new(s: Dictionary, code: String, n: int) -> void:
	s.items[str(s.next)] = {"code":code, "qty":n, "fav":false}
	s.next += 1

func _add(s: Dictionary, code: String, n: int) -> bool:
	if not CATALOG.has(code):
		return false
	var spec: ItemSpec = CATALOG[code]
	for row: Dictionary in s.items.values():
		if row.code == code:
			var take := mini(spec.max_stack - row.qty, n)
			row.qty += take
			n -= take
	while n > 0:
		if s.items.size() >= MAX_ROWS:
			return false
		var size := mini(spec.max_stack,n)
		_new(s,code,size)
		n -= size
	return true

# Somente a cópia passa pelas operações intermediárias. Um erro descarta o lote.
func transact(ops: Array) -> bool:
	if ops.is_empty():
		return false
	var s := snapshot()
	for op: Variant in ops:
		if not op is Array or op.size() < 2 or op.size() > 3 or not op[1] is String:
			return false
		var uid: String = op[1]
		var n := 1
		if op.size() == 3 and op[0] != "merge":
			if not op[2] is int or op[2] < 1 or op[2] > 10000:
				return false
			n = op[2]
		if op[0] in ["add","buy"]:
			if not _add(s,uid,n):
				return false
			if op[0] == "buy":
				if CATALOG[uid].price <= 0 or s.coins < CATALOG[uid].price*n:
					return false
				s.coins -= CATALOG[uid].price*n
			continue
		if not s.items.has(uid):
			return false
		var row: Dictionary = s.items[uid]
		var spec: ItemSpec = CATALOG[row.code]
		if n > row.qty:
			return false
		match op[0]:
			"fav": row.fav = not row.fav
			"equip":
				if spec.slot.is_empty():
					return false
				s.slots[spec.slot] = uid
			"unequip":
				if s.slots.get(spec.slot) != uid:
					return false
				s.slots.erase(spec.slot)
			"split":
				if row.qty <= n:
					return false
				row.qty -= n
				_new(s,row.code,n)
			"merge":
				if op.size() != 3 or not s.items.has(op[2]) or op[2] == uid:
					return false
				var target: Dictionary = s.items[op[2]]
				if target.code != row.code or target.qty + row.qty > spec.max_stack:
					return false
				target.qty += row.qty
				target.fav = target.fav or row.fav
				s.items.erase(uid)
			"consume","sell","deliver":
				if s.slots.get(spec.slot) == uid:
					return false
				if op[0] == "consume" and spec.healing == 0:
					return false
				if op[0] == "deliver" and row.code != "voice":
					return false
				if op[0] == "sell":
					if spec.price < 2:
						return false
					s.coins += floori(spec.price * 0.5)*n
				row.qty -= n
				if row.qty == 0:
					s.items.erase(uid)
			_: return false
	return restore(s)
