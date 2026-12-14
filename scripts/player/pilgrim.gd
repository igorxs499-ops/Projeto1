extends "res://scripts/combat/body.gd"
const C=preload("res://resources/chronicle.gd")
var g
var d
var r
var stamina=100.0
var action=""
var progress=0.0
var duration=0.0
var released=false
var cooldown=0.0
var immune=0.0
var counter=0.0
var guard=0.0
var shield=0.0
var regen=0.0
var chain=0
var chain_timer=0.0
var buffer=0.0
var rolling=Vector3.ZERO
var power=0.0
var charge=0.0
var spell=0
var noise=0.0
var jump_buffer=0.0
var crouched=false
var impacts=0
func setup(game):
    g=game
    r=g.record
    d=r.d
    construct(d.look,d.weapon)
    health=r.max_hp()
    hp=d.hp
    stamina=r.max_sp()
    rotation.y=PI
func busy():return action!="" or stagger>0
func spend(v):
    if stamina<v:return false
    stamina-=v
    regen=.48
    return true
func begin(key,clip,length):
    duration=length
    progress=0
    released=false
    action=key
    guard=0
    animate(clip,length,0,true)
func target(range_limit):
    if g.locked and g.locked.hp>0 and position.distance_to(g.locked.position)<range_limit:return g.locked
    var best=null
    var limit=range_limit+2.0
    for foe in g.enemies:
        if foe.hp<=0 or (foe.boss and not foe.awake):continue
        var v=foe.position-position
        var score=v.length()+1.4*(1.0-forward().dot(v.normalized()))
        if score<limit and v.length()<=range_limit and sight(foe.position):
            best=foe
            limit=score
    return best
func attack(heavy,q):
    var w=C.WEAPONS[d.weapon]
    if not spend(w.cost*(1.65 if heavy else 1)):return
    var foe=target(4.5)
    if foe:face(foe.position-position)
    var riposte=counter>0
    counter=0
    chain=(chain+1)%3 if chain_timer>0 else 0
    power=r.damage()*(1.72+q*1.11 if heavy else (1.0+chain*.13))
    if riposte or (chain==2 and 3 in d.skill):power*=1.86
    var clip="Cleave" if heavy else ("Return" if chain==1 else w.anim)
    var length=w.time*(1.52 if heavy else .94)/(1+.018*d.stats[2])
    if riposte:length*=.77
    chain_timer=length+.66
    begin("heavy" if heavy else "hit",clip,length)
    buffer=0
    noise=1
func melee():
    var w=C.WEAPONS[d.weapon]
    var heavy=action=="heavy"
    g.audio.play("slash",position)
    g.arc(position,rotation.y,w.reach,Color("ffd392") if heavy else Color("ffe9c9"))
    for foe in g.enemies:
        if foe.hp<=0 or (foe.boss and not foe.awake):continue
        var v=foe.position-position
        if v.length()>w.reach+.32*foe.scale_factor or flat(v).normalized().dot(forward())<.18 or not sight(foe.position):continue
        var crit=foe.stagger>0 or randf()<.035+.009*d.stats[2]
        foe.hurt(power*(1.58 if crit else 1.0),44 if heavy else 19,d.rune[d.weapon],crit)
        impacts+=1
        g.camera.shake=.057 if heavy else .024
func cast():
    var sp=d.spell
    if cooldown>0:return
    if d.mp<C.SPELLS[sp][1]:
        g.note("Mana insuficiente")
        return
    spell=sp
    var foe=target(17)
    if foe and sp<6:face(foe.position-position)
    d.mp-=C.SPELLS[sp][1]
    cooldown=C.SPELLS[sp][2]
    begin("cast","Invoke",.73)
    noise=1
func magic():
    var amount=(29+4*d.stats[3]+d.stats[4])*(1.28 if 5 in d.skill else 1.0)*(1.17 if weapon==2 else 1.0)*(1.15 if 4 in d.boss else 1.0)
    var color=Color(C.SPELLS[spell][3])
    g.audio.play("peal"+str(spell),position)
    g.spark(position+Vector3.UP*1.24,color)
    if spell==6:hp=minf(r.max_hp(),hp+27+d.stats[4]*5)
    elif spell==7:shield=8
    elif spell==5:
        var dead=0
        for foe in g.enemies:
            if foe.hp<=0:dead+=1
        g.wave(position,7.6,color)
        for foe in g.enemies:
            if foe.hp>0 and foe.position.distance_to(position)<7.6 and sight(foe.position):foe.hurt(amount+dead*5,33,spell)
    else:
        var foe=target(17)
        var dir=forward() if not foe else flat(foe.position-position).normalized()
        g.bolt(position+Vector3.UP*1.23,dir,spell,amount,false)
func drink():
    if d.flask<1:g.note("Frasco vazio")
    elif hp<r.max_hp() or d.mp<r.max_mp():
        begin("drink","Drink",.9)
func execute():
    if action in ["hit","heavy"]:melee()
    elif action=="cast":magic()
    elif action=="drink":
        d.flask-=1
        hp=minf(r.max_hp(),hp+57+(14 if 3 in d.boss else 0)+d.stats[4]*2)
        d.mp=minf(r.max_mp(),d.mp+32)
        g.spark(position+Vector3.UP,Color("bdf6af"))
        g.audio.play("flask",position)
func receive(foe,value,poise):
    if immune>0 or hp<=0:return
    if guard>0 and forward().dot(flat(foe.position-position).normalized())>-.06:
        g.audio.play("steel",position)
        if guard<(.31 if 4 in d.skill else .205):
            counter=1.24
            stamina=minf(r.max_sp(),stamina+25)
            foe.interrupt(1.22)
            g.note("Aparo  ·  contra-ataque disponível")
            g.spark(position+Vector3.UP,Color("fff0b0"))
            return
        posture+=poise
        if spend(12) and posture<100:value*=.16
        else:
            guard=0
            posture=0
            stagger=.83
    if shield>0:value*=.39
    hp=maxf(0,hp-value*maxf(.52,1.0-d.stats[5]*.026))
    immune=.34
    struck()
    g.camera.shake=.085
    g.audio.play("crash",position)
    if guard<=0 and action!="heavy":
        stagger=maxf(stagger,.28)
        action=""
        animate("Stagger",stagger)
    if hp<=0:
        die()
        g.lose()
func tick(dt):
    var input=g.controls
    timers(dt)
    for key in ["cooldown","counter","shield","immune","chain_timer","regen","noise","buffer"]:
        set(key,maxf(0,get(key)-dt))
    posture=maxf(0,posture-dt*14)
    d.mp=minf(r.max_mp(),d.mp+dt*(2.4+d.stats[4]*.29))
    if regen<=0:stamina=minf(r.max_sp(),stamina+dt*(29+d.stats[5]*1.6)*(1 if guard<=0 else .29))
    var axes=input.movement()
    var v=Vector3(axes.x,0,axes.y).rotated(Vector3.UP,g.camera.yaw)
    if input.tap("lock"):
        if g.locked:g.locked=null
        else:g.locked=target(18)
    if input.tap("next"):
        d.spell=(d.spell+1)%8
        g.note(C.SPELLS[d.spell][0]+"  ·  "+C.SPELLS[d.spell][4])
    if input.tap("hit"):buffer=.25
    jump_buffer=.17 if input.tap("jump") else maxf(0,jump_buffer-dt)
    if input.tap("crouch"):crouched=not crouched
    if stagger>0:
        walk(Vector3.ZERO,dt)
        return
    if input.tap("roll") and (action=="" or progress>.68) and spend(22):
        rolling=v.normalized() if v.length()>.04 else forward()
        face(rolling)
        begin("roll","Roll",.62)
        immune=.31+.009*d.stats[6]
        g.audio.play("slash",position,.51)
    if action=="":
        if input.tap("use"):g.interact()
        elif input.tap("drink"):drink()
        elif input.tap("cast"):cast()
        elif input.tap("heavy"):attack(true,input.queued_charge)
        elif buffer>0:attack(false,0)
        elif jump_buffer>0 and is_on_floor() and spend(12):
            jump_buffer=0
            velocity.y=7.0
            begin("jump","Leap",.71)
    if action!="":
        progress+=dt/duration
        if progress>=.54 and not released:
            released=true
            execute()
        var rush=Vector3.ZERO
        if action=="roll":rush=rolling*7.52*clampf(1.4-progress,0,1)
        if action=="jump":rush=v*4.4
        if action in ["hit","heavy"] and progress>.27 and progress<.57:rush=forward()*2.35
        walk(rush,dt)
        if progress>=1:action=""
        return
    var running=(input.down("sprint") or input.stick.length()>.96) and stamina>1 and v.length()>.1 and not crouched
    guard=guard+dt if input.down("guard") else 0.0
    var speed=7.25 if running else 4.87
    if running:spend(dt*8)
    if crouched:speed=2.23
    if guard>0 or input.down("heavy"):speed=2.16
    speed*=clampf(1.04+.011*d.stats[6]-.018*C.WEAPONS[weapon].mass,.8,1.22)
    if g.locked:face(g.locked.position-position,minf(1,dt*16))
    elif v.length()>.06:face(v,minf(1,dt*16))
    walk(v*speed,dt)
    var real=flat(velocity).length()
    if guard>0:animate("Guard")
    elif input.down("heavy"):animate("Guard")
    elif crouched:animate("Creep")
    elif g.locked and real>1 and forward().dot(v)<-.42:animate("Back")
    elif g.locked and real>1 and absf(forward().dot(v))<.39:animate("Side")
    else:animate("Walk" if real>0 else "Vigil",0,real)
    if real>.6:
        step_timer-=dt
        if step_timer<=0:
            step_timer=1.64/real
            noise=.08 if crouched else (.86 if running else .45)
            g.audio.play("snow" if d.zone==2 else ("mud" if d.zone==3 or abs(position.x)>6 else "step"),position,.56)
