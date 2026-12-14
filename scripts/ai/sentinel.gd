extends "res://scripts/combat/body.gd"
const C=preload("res://resources/chronicle.gd")
var g
var boss=false
var awake=false
var tag=""
var home
var state="patrol"
var agent
var next_path=0.0
var check=0.0
var memory=0.0
var spotted=false
var last
var cycle=0
var pattern=0
var phase=1
var window=0.0
var windup=0.0
var reach=0.0
var mark
var crown=0
var clock=0.0
var tick_fire=0.0
var body_type=0
var recoil=0.0
var burn_stacks=0
var roll_dir=1
var rite=0.0
var field
func setup(game,id,p,chief=false):
    g=game
    var zone=g.d.zone
    home=p
    last=p
    position=p
    boss=chief
    crown=C.ZONES[zone].crown
    tag=str(zone)+"/"+str(id)
    clock=id*.84
    body_type=(id+zone)%3
    var w=[0,1,2][body_type]
    if chief:w=[0,2,1,-1,-1,0][crown]
    construct([0,2,0,1,0],w,crown if chief else (6+id%2),[1.52,1.73,1.58,1.78,1.82,1.57][crown] if chief else 1.02)
    health=(214+zone*42) if boss else (56+11*zone+7*body_type)
    hp=health
    agent=NavigationAgent3D.new()
    add_child(agent)
    agent.path_desired_distance=.56
    agent.target_desired_distance=.61
    agent.radius=.39
    agent.path_postprocessing=NavigationPathQueryParameters3D.PATH_POSTPROCESSING_CORRIDORFUNNEL
    roll_dir=1 if id%2==0 else -1
func hurt(amount,force,element=-1,crit=false):
    if hp<=0 or (boss and not awake):return
    if state=="evade" and window>.18:return
    if rite>0:
        amount*=.38 if element==C.ZONES[g.d.zone].weak else .1
        force=0
    if boss and phase==1 and hp-amount<health*.48 and hp>health*.52:
        amount=hp-health*.48
    if element==C.ZONES[g.d.zone].weak:amount*=1.48
    elif element>=0 and element==(crown+2)%6:amount*=.79
    if state=="guard" and element<0:
        amount*=.32
        force*=1.51
        g.audio.play("steel",position)
    if element==1:slow=2.65
    if element==0:burn=3.0
    if element==3:g.hero.hp=minf(g.record.max_hp(),g.hero.hp+amount*.38)
    if element==4:force+=41
    hp=maxf(0,hp-amount)
    posture+=force
    memory=5.8
    last=g.hero.position
    struck()
    g.audio.play("crash",position)
    g.spark(position+Vector3.UP*scale_factor,Color("ffbc68"))
    g.hud.number(position+Vector3.UP*(1.79*scale_factor),int(ceil(amount)),crit)
    if hp<=0:
        if is_instance_valid(field):field.queue_free()
        die()
        state="dead"
        g.victory(self)
    elif posture>=(108 if boss else 52) or (not boss and force>=32):
        interrupt(1.08 if posture>=52 else .47)
    elif not boss and state=="patrol":interrupt(.24)
func interrupt(length):
    if hp<=0:return
    stagger=length
    state="stun"
    window=0
    posture=0
    animate("Stagger",minf(length,.75),0,true)
func navigate(dest,dt):
    if sight(dest):return flat(dest-position).normalized()
    next_path-=dt
    if next_path<=0:
        agent.target_position=dest
        next_path=.36
    if NavigationServer3D.map_get_iteration_id(get_world_3d().navigation_map)==0:return Vector3.ZERO
    return flat(agent.get_next_path_position()-position).normalized()
func perceive(dt,dist,dir):
    check-=dt
    if check<=0:
        check=.18
        var seen=dist<=(18.0 if boss else (5.6 if g.hero.crouched else 10.0)) and (dist<3.5 or forward().dot(dir)>.16 or memory>0)
        var heard=dist<g.hero.noise*11
        spotted=(seen or heard) and sight(g.hero.position)
        if spotted:
            if memory<=0 and not boss:
                g.audio.play("growl",position,.58)
                for f in g.enemies:
                    if f!=self and not f.boss and f.hp>0 and f.position.distance_to(position)<6 and sight(f.position):
                        f.last=position
                        f.memory=maxf(f.memory,2.4)
            last=g.hero.position
            memory=5.2
        elif heard and not boss:
            last=position+dir*minf(dist,3.4)
            memory=1.8
    memory=maxf(0.0,memory-dt)
func prepare(dist):
    cycle+=1
    # 0 horizontal, 1 golpe vertical, 2 projétil, 3 onda, 4 investida, 5 rajada.
    var decks=[[4,0,1,4],[2,0,3,2],[1,0,3,1],[3,4,3,1],[5,4,0,5],[4,2,1,3]]
    pattern=decks[crown][(cycle-1)%4] if boss else (2 if body_type==2 and dist>3.5 else (1 if cycle%3==0 else 0))
    if boss and phase==2 and cycle%3==0:pattern=[3,5,4,5,3,5][crown]
    if dist>5 and pattern not in [2,4,5]:pattern=4
    if not boss and pattern==4:pattern=2
    reach=[2.16,2.48,15.0,4.7,3.1,15.0][pattern]+(.62 if boss else 0.0)
    windup=[.68,.97,.84,1.23,.84,1.08][pattern]*(.84 if phase==2 else 1.0)
    window=windup
    state="windup"
    mark=g.hero.position
    face(mark-position)
    animate(["Claw","Cleave","Invoke","Pray","Lunge","Invoke"][pattern],windup/.56,0,true)
    g.audio.play("growl",position,.6)
func release():
    var power=(14+g.d.zone*2.4)*(1.38 if boss else 1.0)
    var delta=g.hero.position-position
    var dist=delta.length()
    if pattern in [2,5]:
        var spread=[0] if pattern==2 else [-.32,0,.32]
        for a in spread:g.bolt(position+Vector3.UP*1.13,forward().rotated(Vector3.UP,a),g.d.zone%6,power,true,self)
    else:
        if pattern==3:g.wave(position,reach,Color("ff8251"))
        else:g.arc(position,rotation.y,reach,Color("ff7447"))
        g.audio.play("slash",position)
        var in_arc=pattern==3 or forward().dot(flat(delta).normalized())>.28
        if dist<=reach and in_arc and sight(g.hero.position):
            if pattern!=3 or delta.y<.74:g.hero.receive(self,power*(1 if pattern==0 else 1.32),26 if pattern==0 else 44)
    state="recover"
    window=(.97 if boss else 1.16)*(.7 if phase==2 else 1.0)
func tick(dt):
    if hp<=0:return
    var p=g.hero
    var dist=position.distance_to(p.position)
    if boss and not awake:
        if p.position.z< -13.6 and g.d.zone in g.d.relic:
            awake=true
            g.encounter(self)
        return
    if dist>24 and memory<=0:
        if art.visible:art.visible=false
        tree.active=false
        return
    art.visible=true
    timers(dt)
    if slow>0:dt*=.65
    clock+=dt
    if burn>0:
        burn-=dt
        tick_fire-=dt
        if tick_fire<=0:
            tick_fire=.9
            hurt(4,1)
            if hp<=0:return
    if rite>0:
        pulse(dt)
        walk(Vector3.ZERO,dt)
        return
    if stagger>0:
        walk(Vector3.ZERO,dt)
        return
    var dir=flat(p.position-position).normalized()
    if boss and phase==1 and hp<health*.52:
        phase=2
        ritual()
        return
    window-=dt
    posture=maxf(0,posture-dt*(3 if boss else 5))
    if state=="windup":
        if window>windup*.45 and sight(p.position):face(dir,minf(1,dt*6.5))
        var rush=pattern==4 and window<.34
        walk(forward()*9 if rush else Vector3.ZERO,dt)
        if window<=0:release()
        return
    if state in ["recover","guard","evade"] and window>0:
        if state=="recover" and window<.39 and not boss and cycle%3==1 and dist<3:
            state="guard"
            window=.68
            animate("Guard")
        elif state=="recover" and window<.32 and cycle%4==2 and dist<3:
            state="evade"
            window=.48
            animate("Back")
        walk(-dir*4 if state=="evade" else Vector3.ZERO,dt)
        return
    perceive(dt,dist,dir)
    var dest=home
    var speed=1.34
    var leash=position.distance_to(home)
    if boss and p.position.z> -11:
        memory=0
        spotted=false
    if leash>(18 if boss else 14) or (state=="return" and leash>1.25):
        state="return"
        memory=0
        speed=3.48
    elif memory>0:
        state="pursue" if spotted else "search"
        dest=last
        speed=3.35 if boss else 2.83
        if phase==2:speed+=.86
        var ranged=(boss and cycle%2==0 and crown!=2) or (not boss and body_type==2)
        if spotted and dist<=(8.1 if ranged else (3 if boss else 1.85)) and sight(p.position):
            prepare(dist)
            return
        if spotted and dist>3.55 and not boss:dest+=Vector3(-dir.z,0,dir.x)*roll_dir*1.07
    else:
        state="patrol"
        dest=home+Vector3(sin(clock*.61)*1.8,0,cos(clock*.61)*1.38)
    var motion=navigate(dest,dt)*speed if position.distance_to(dest)>.45 else Vector3.ZERO
    face(motion,minf(1,dt*6.8))
    walk(motion,dt)
    animate("Walk",0,flat(velocity).length())

# A troca de fase anuncia um efeito de arena antes que o dano seja possível.
func ritual():
    var colors=["ffbc7c","df8052","e29446","cbb5ec","85dfd7","ffea99"]
    var names=["O juramento da aurora","Raízes sob seus pés","A coroa incandescente","O último dobre","A espiral do Abismo","O céu em queda"]
    rite=2.35
    state="recover"
    window=rite+.25
    mark=g.hero.position
    var shade=Color(colors[crown])
    var center=mark if crown in [1,5] else position
    var radius=[4.6,3.7,5.4,7.0,3.0,4.4][crown]
    field=g.effects.telegraph(center,radius,shade)
    animate("Pray",rite,0,true)
    g.note(names[crown]+"   ·   "+["Saia do círculo","Afaste-se das raízes","Recue","Pule a onda","Evite os ecos","Corra para fora"][crown])
    g.audio.play("peal8",position)
func pulse(dt):
    var old=rite
    rite-=dt
    field.rotation.y+=dt*2
    field.position.y=.12+sin(rite*13)*.022
    field.material_override.albedo_color.a=.54+.38*absf(cos(rite*7))
    if crown==4 and (old>1.55 and rite<=1.55 or old>.8 and rite<=.8):
        var rot=1.0 if rite>.8 else .48
        for i in 6:g.bolt(position+Vector3.UP,(forward()).rotated(Vector3.UP,rot+TAU*i/6),1,12,true,self)
    if rite>0:return
    field.queue_free()
    var c=mark if crown in [1,5] else position
    var radius=[4.6,3.7,5.4,7,3,4.4][crown]
    g.wave(c,radius,Color("ffd482"))
    g.audio.play("gate",c)
    var p=g.hero
    if flat(p.position-c).length()<=radius and sight(p.position) and (crown!=3 or p.position.y<.52):
        p.receive(self,24+g.d.zone*2,53)
    if crown in [2,5]:
        for i in 8:
            var dir=Vector3.FORWARD.rotated(Vector3.UP,TAU*i/8)
            g.bolt(c+Vector3.UP,dir,0,12,true,self)
    if crown==0:cycle=0
    window=.64
