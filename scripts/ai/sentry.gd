class_name Sentry
extends Fighter

var home: Vector3
var boss := false
var rest := 0.0
var stagger := 0
var max_hp := 64
var sleeping := 0.0
var alert := false

func setup(audio: Sound, pos: Vector3, chief: bool) -> void:
	boss = chief
	# A coroa pertence ao personagem inventado de Salfrio.
	max_hp = 155 if boss else 64
	hp = max_hp
	position = pos
	home = pos
	build(audio,Color("254046") if boss else Color("39383a"),1.3 if boss else 1.04)
	shield.visible = boss
	if boss:
		joints.Body.add_child(preload("res://assets/creatures/coroa.glb").instantiate())

func step(dt: float, hero: Hero) -> String:
	if hp <= 0:
		return ""
	var gap := hero.position - position
	var distance := gap.length()
	if distance > 18:
		sleeping += dt
		if sleeping < .24:
			return ""
		dt = sleeping
		sleeping = 0
	rest = maxf(0,rest-dt)
	if distance < (9 if boss else 7) and (facing().dot(gap.normalized())>.15 or distance<3 or hero.velocity.length()>4):
		alert = true
	if distance>13 or home.distance_to(position)>12:
		alert = false
	var dest := hero.position if alert else home+Vector3(sin(breath*.61)*1.6,0,0)
	var aim := dest-position
	aim.y = 0
	var speed := 0.0
	if hurt <= 0 and strike <= 0 and rest<=0:
		if aim.length()>.1:
			rig.rotation.y = lerp_angle(rig.rotation.y,atan2(aim.x,aim.z),1-exp(-6*dt))
		if alert and distance < (2.32 if boss else 1.84):
			start_attack(boss,1.22 if boss else 1.02)
			rest = length+.84
		elif aim.length()>.32:
			speed = (2.28 if alert else .84)
	velocity = aim.normalized()*speed + Vector3.DOWN*2
	move_and_slide()
	pose(dt,speed)
	if active_hit() and reaches(hero,3.0 if boss else 2.28,.36):
		return hero.receive(self,37 if boss else 24)
	return ""

func take_hit(hero: Hero) -> void:
	alert = true
	var n := hero.stats.x * (2 if hero.heavy else 1)
	hp = maxi(0,hp-n)
	stagger += 2 if hero.heavy else 1
	if hp <= 0:
		visible = false
		collision_layer = 0
		sound.play_at("eco",position)
	elif stagger >= (4 if boss else 2):
		stagger = 0
		stun(.78)
	else:
		sound.play_at("impacto",position)
