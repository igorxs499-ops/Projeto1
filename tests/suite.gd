extends SceneTree

var count := 0
var fail := 0

func check(ok: bool, scenario: String) -> void:
	count += 1
	if not ok:
		fail += 1
		printerr("FALHOU · ",scenario)

func _initialize() -> void:
	var b := Bag.new()
	check(b.transact([["add","axe"],["add","shield"],["add","root",13],["equip","1"],["equip","2"]]),"montagem")
	check(b.stats() == Vector2i(25,6) and b.snapshot().items.size() == 4,"equipamento e pilhas")
	var prior := b.snapshot()
	for ops: Array in [[["sell","1"]],[["sell","3"],["equip","3"]],[["merge","3","3"]],[["merge","3","4"]],[["consume","4",2]],[["add","ore",80]],[["buy","shield"]],[["buy","voice"]],[["add","root",-2]],[["split","4",0]],[["add","bad"]],[["equip","404"]],[["buy","root",1.5]]]:
		check(not b.transact(ops) and prior == b.snapshot(),str(ops))
	check(b.transact([["split","3",5],["fav","5"],["merge","5","3"]]) and b.snapshot().items["3"].fav,"dividir e unir")
	check(b.transact([["unequip","2"],["sell","2"],["buy","root"]]) and b.snapshot().coins == 13 and b.stats().y == 0,"negócio")
	var bad := b.snapshot()
	bad.slots.principal = "3"
	check(not b.restore(bad),"slot errado")
	bad = b.snapshot()
	bad.items["1"].qty = -3
	check(not b.restore(bad),"quantidade inválida")
	var folder := "user://qa_"+str(Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(folder)
	var a := Archive.new(folder)
	var data := {"version":2,"bag":b.snapshot(),"time":"00","pos":Vector3.ZERO,"hp":71,"quest":0,"loot":[],"dead":[]}
	check(a.store(0,data) and a.load_slot(0) == data,"roundtrip")
	data.hp = 85
	check(a.store(0,data) and a.store(1,data),"slots")
	var f := FileAccess.open(a.path(0)+".tmp",FileAccess.WRITE)
	f.store_string("interrupção")
	f.close()
	check(a.load_slot(0).hp == 85,"temporário incompleto")
	f = FileAccess.open(a.path(0),FileAccess.WRITE)
	f.store_string("corrompido")
	f.close()
	check(a.load_slot(0).hp == 71 and a.load_slot(1).hp == 85,"backup")
	for v: int in [1,3]:
		var tmp := data.duplicate(true)
		tmp.version = v
		tmp.erase("loot")
		var bytes := var_to_bytes(tmp)
		f = FileAccess.open(a.path(2),FileAccess.WRITE)
		f.store_buffer(a._checksum(bytes))
		f.store_buffer(bytes)
		f.close()
		if v == 1:
			check(a.load_slot(2) == data,"migração")
		else:
			check(a.load_slot(2).has("future") and not a.store(2,data),"versão futura intacta")
	var q := Quality.new()
	for i: int in 6:
		q.select(i)
		q.apply(root)
		check(Engine.max_fps == q.get_value(11) and is_equal_approx(root.scaling_3d_scale,q.percent()/100.0),"perfil "+str(i))
	q.select(2)
	for i: int in 100:
		q.sample(.05)
	check(q.percent()==70,"não reduzir silenciosamente")
	q.adaptive = true
	for i: int in 64:
		q.sample(.05)
	check(q.percent()==65,"adaptação opt-in")
	print("TESTES ",count," | FALHAS ",fail)
	quit(fail)
