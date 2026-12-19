class_name Hero
extends Fighter

var bag := Bag.new()
var stamina := 100.0
var evasion := 0.0
var guard_time := 0.0
var delay := 0.0
var dodge_dir := Vector3.ZERO
var yaw := 0.0
var pitch := -.09
var pivot := Node3D.new()
var arm := SpringArm3D.new()
var lens := Camera3D.new()
var stats := Vector2i(6,0)
var locked: Fighter
const STEP_HEIGHT := .28
var stair_query := PhysicsTestMotionParameters3D.new()
var stair_result := PhysicsTestMotionResult3D.new()

func setup(audio: Sound) -> void:
	build(audio,Color.WHITE,1.0,true)
	rig.rotation.y = PI
	bag.changed.connect(sync_gear)
	bag.transact([["add","axe"],["add","shield"],["add","root",3],["equip","1"],["equip","2"]])
	add_child(pivot)
	pivot.position = Vector3(.26,1.52,0)
	pivot.add_child(arm)
	arm.collision_mask = 1
	arm.spring_length = 4.45
	arm.margin = .16
	arm.add_excluded_object(get_rid())
	arm.add_child(lens)
	lens.fov = 54
	lens.near = .08
	lens.current = true

func sync_gear() -> void:
	var s := bag.snapshot()
	axe.visible = s.slots.has("principal")
	shield.visible = s.slots.has("escudo")
	stats = bag.stats()

func use_root() -> bool:
	if hp == 100 or hp <= 0 or not bag.transact([["consume",bag.first("root")]]):
		return false
	hp = mini(100,hp+Bag.CATALOG.root.healing)
	sound.play_at("eco",position)
	return true

func spend(n: float) -> bool:
	if stamina < n:
		return false
	stamina -= n
	delay = .68
	return true

func walk(dt: float, move: Vector2, actions: Dictionary, guard: bool, sprint: bool) -> void:
	if locked and (locked.hp <= 0 or locked.position.distance_to(position)>15):
		locked = null
	if locked:
		var d := locked.position - position
		yaw = lerp_angle(yaw,atan2(-d.x,-d.z),1-exp(-8*dt))
	pivot.rotation.y = lerp_angle(pivot.rotation.y,yaw,1-exp(-16*dt))
	arm.rotation.x = lerpf(arm.rotation.x,clampf(pitch,-1.04,.46),1-exp(-16*dt))
	var dir := Vector3(move.x,0,move.y).rotated(Vector3.UP,yaw).limit_length()
	delay = maxf(0,delay-dt)
	evasion = maxf(0,evasion-dt)
	var free := hurt<=0 and strike<=0 and evasion<=0
	blocked = free and guard and stamina>2
	guard_time = guard_time+dt if blocked else 0.0
	if free:
		if actions.has("dodge") and spend(24):
			evasion = .36
			blocked = false
			dodge_dir = dir.normalized() if dir.length()>.15 else -facing()
		elif actions.has("heavy") and spend(36):
			start_attack(true,.95)
		elif actions.has("hit") and spend(16):
			start_attack(false,.51)
		elif actions.has("jump") and is_on_floor() and spend(12):
			velocity.y = 5.5
	if not locked and dir.length()>.1 and strike<=0 and evasion<=0:
		rig.rotation.y = lerp_angle(rig.rotation.y,atan2(dir.x,dir.z),1-exp(-19*dt))
	elif locked:
		rig.rotation.y = yaw+PI
	var speed := 3.75
	if blocked or strike>0:
		speed = 1.1
	elif sprint and dir.length() > .1 and spend(dt*11):
		speed = 6.1
	if delay <= 0:
		stamina = minf(100,stamina+dt*(8 if blocked else 24))
	var target := dodge_dir*8.2 if evasion > 0 else dir*speed
	if hurt > 0:
		target = Vector3.ZERO
	velocity.x = move_toward(velocity.x,target.x,dt*47)
	velocity.z = move_toward(velocity.z,target.z,dt*47)
	velocity.y -= 16*dt
	var origin := global_transform
	var grounded := is_on_floor() and velocity.y<=0
	var stride := Vector3(velocity.x,0,velocity.z)*dt
	move_and_slide()
	if grounded and is_on_wall() and stride.length_squared() > .00008:
		_climb_step(origin,stride,dt)
	pose(dt,Vector2(velocity.x,velocity.z).length(),evasion>0)

func _climb_step(origin: Transform3D, stride: Vector3, dt: float) -> void:
	stair_query.margin = .003
	stair_query.from = origin
	stair_query.motion = Vector3.UP*STEP_HEIGHT
	if PhysicsServer3D.body_test_motion(get_rid(),stair_query):
		return
	var raised := origin
	raised.origin.y += STEP_HEIGHT
	stair_query.from = raised
	stair_query.motion = stride
	if PhysicsServer3D.body_test_motion(get_rid(),stair_query):
		return
	raised.origin += stride
	stair_query.from = raised
	stair_query.motion = Vector3.DOWN*(STEP_HEIGHT+.061)
	if not PhysicsServer3D.body_test_motion(get_rid(),stair_query,stair_result):
		return
	var normal := stair_result.get_collision_normal()
	var landing := raised.origin+stair_result.get_travel()
	if normal.y < cos(floor_max_angle) or landing.y-origin.origin.y < .024:
		return
	global_position = landing
	velocity.x = stride.x/dt
	velocity.z = stride.z/dt
	velocity.y = 0.0
	apply_floor_snap()


func receive(attacker: Fighter, amount: int) -> String:
	if evasion > .065:
		return "Esquiva"
	if blocked and facing().dot((attacker.position-position).normalized())>.12:
		if guard_time < .23 and spend(5):
			attacker.stun(1.32)
			return "Aparo perfeito"
		if spend(19):
			sound.play_at("impacto",position)
			hp = maxi(0,hp-(0 if shield.visible else 5))
			return "Bloqueio"
	hp = maxi(0,hp-maxi(1,amount-stats.y))
	stun(.34)
	return "−%d de vida" % maxi(1,amount-stats.y)
