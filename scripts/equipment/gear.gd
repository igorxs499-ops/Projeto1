class_name Gear
extends RefCounted

const SLOTS := ["cabeça","tronco","ombros","braços","mãos","cintura","pernas","pés","capa","amuleto","anel1","anel2","principal","secundária","escudo","distância"]

static func valid(items: Dictionary, slots: Dictionary, catalog: Dictionary) -> bool:
	for slot: Variant in slots:
		var uid: Variant = slots[slot]
		if not SLOTS.has(slot) or not items.has(uid):
			return false
		var spec: ItemSpec = catalog[items[uid].code]
		if spec.slot != slot or items[uid].qty != 1:
			return false
	return true

static func stats(state: Dictionary, catalog: Dictionary) -> Vector2i:
	var value := Vector2i(6, 0)
	for uid: String in state.slots.values():
		var spec: ItemSpec = catalog[state.items[uid].code]
		value += Vector2i(spec.attack, spec.defense)
	return value
