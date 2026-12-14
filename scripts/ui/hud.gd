extends Control
const TITLE=preload("res://assets/ui/Cinzel.ttf")
const GOLD=Color("dfbd84")
const PALE=Color("f9ead0")
const DARK=Color("0b111aeb")
var g
var font
var hits=[]
var touch={}
var objective
func setup(game):
    g=game
    font=ThemeDB.fallback_font
    set_anchors_and_offsets_preset(PRESET_FULL_RECT)
    mouse_filter=MOUSE_FILTER_IGNORE
func label(s,p,sz=17,c=PALE,center=true,fancy=false):
    var f=TITLE if fancy else font
    if center:p.x-=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*.5
    draw_string_outline(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,5,Color("0b0d13bf"))
    draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
func diamond(p,r,c=GOLD,solid=false):
    var pts=PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r*.75,p+Vector2.DOWN*r,p+Vector2.LEFT*r*.75,p+Vector2.UP*r])
    if solid:draw_colored_polygon(pts,c)
    else:draw_polyline(pts,c,1.6,true)
func ring(p,r,c=GOLD,w=1.3):
    draw_arc(p,r,0,TAU,48,c,w,true)
func line(a,b,c=GOLD,w=1.5):draw_line(a,b,c,w,true)
func meter(x,y,w,h,pct,color,edge=true):
    draw_rect(Rect2(x-2,y-2,w+4,h+4),DARK)
    if edge:draw_rect(Rect2(x-2,y-2,w+4,h+4),Color("b59867"),false,1)
    var a=clampf(pct,0,1)*w
    draw_rect(Rect2(x,y,a,h),color)
    draw_rect(Rect2(x,y,a,h*.23),color.lightened(.34))
    if a>0:line(Vector2(x+a,y),Vector2(x+a,y+h),PALE,1.2)
func number(pos,value,crit):
    hits.append([pos,value,crit,Time.get_ticks_msec()])
func aim():
    var i=g.d.zone
    if i in g.d.boss:return "exit"
    if i not in g.d.talk and i not in g.d.relic:return "npc"
    if i not in g.d.relic:return "relic"
    if g.hero.position.z> -12:return "gate"
    return ""
func projected(p):return g.camera.unproject_position(p)
func draw_world():
    var main=aim()
    for key in g.level.points:
        if key=="gate":continue
        var p=g.level.points[key]
        var is_goal=key==main
        var dist=p.distance_to(g.hero.position)
        if dist>8.5 and not is_goal:continue
        var q=p+Vector3.UP*(2.31 if key=="npc" else (3.4 if key in ["rest","exit"] else 1.7))
        if g.camera.is_position_behind(q):continue
        var pos=projected(q)
        if pos.y<96 or pos.y>size.y-115:continue
        diamond(pos,12 if is_goal else 7,DARK,true)
        diamond(pos,13 if is_goal else 8,GOLD if is_goal else PALE)
        if is_goal:
            diamond(pos,5,GOLD,true)
            label("%d m"%roundi(dist),pos+Vector2(0,-21),15)
    var dest=Vector3(0,0,-12) if main=="gate" else g.level.points.get(main)
    if dest!=null and not g.boss:
        var vec=dest-g.hero.position
        var angle=wrapf(atan2(-vec.x,-vec.z)-g.camera.yaw,-PI,PI)
        var mid=Vector2(size.x*.5,46)
        line(mid-Vector2(138,0),mid+Vector2(138,0),Color("ddbf8880"),1)
        for i in range(-6,7):
            var x=mid+Vector2(i*22,0)
            line(x+Vector2.UP*(6 if i%3==0 else 3),x+Vector2.DOWN*3,GOLD,1)
        diamond(mid+Vector2(-angle*42,0),10,GOLD,true)
        label(g.record.mission(),mid+Vector2(0,34),17)
    for f in g.enemies:
        if f.hp<=0 or (f.boss and not f.awake):continue
        var dist=f.position.distance_to(g.hero.position)
        var p=f.position+Vector3.UP*(f.scale_factor*2.14)
        if dist>16 or g.camera.is_position_behind(p) or not g.hero.sight(f.position):continue
        var pos=projected(p)
        if not f.boss:
            meter(pos.x-48,pos.y,96,6,f.hp/f.health,Color("bd4640"))
            if f.posture>0:meter(pos.x-42,pos.y+9,84,2,f.posture/52,Color("eda55a"),false)
        if f==g.locked:
            var q=projected(f.position+Vector3.UP*(f.scale_factor*1.15))
            ring(q,9,PALE)
            diamond(q,4,PALE,true)
        if f.state=="windup":
            var q=projected(f.position+Vector3.UP*f.scale_factor*1.75)
            draw_arc(q,22,-PI/2,TAU*(1-f.window/f.windup)-PI/2,32,Color("ff8547"),4,true)
            label("!",q+Vector2(0,8),26,Color("ffb175"))
    for n in hits.duplicate():
        var t=(Time.get_ticks_msec()-n[3])*.001
        if t>.84:hits.erase(n)
        elif not g.camera.is_position_behind(n[0]):
            label(str(n[1]),projected(n[0])+Vector2(26,-t*83),27 if n[2] else 21,GOLD if n[2] else PALE)
func glyph(key,p,r):
    var c=PALE
    var unit=r*.46
    var pts=[]
    match key:
        "hit","heavy":
            var v=Vector2(.71,-.71)
            var w=v.orthogonal()
            for a in [1,-1]:
                line(p-v*unit*.42+w*a*3,p+v*unit*1.21,c,2.4 if key=="hit" else 4)
            line(p-v*unit*.4-w*unit*.52,p-v*unit*.4+w*unit*.52,c,2.2)
            line(p-v*unit*.44,p-v*unit,c,2.8)
            if key=="heavy":line(p+Vector2(-unit,-unit*.3),p+Vector2(0,-unit*1.31),GOLD,2)
        "roll":
            for i in [-.51,.25]:
                var a=p+Vector2(unit*i,0)
                line(a+Vector2(-.3,-.81)*unit,a+Vector2(.39,0)*unit,c,2.7)
                line(a+Vector2(.39,0)*unit,a+Vector2(-.3,.81)*unit,c,2.7)
        "guard":pts=[[-.8,-.8],[0,-1],[.8,-.8],[.65,.34],[0,1],[-.65,.34],[-.8,-.8]]
        "cast":
            diamond(p,unit*1.14,c)
            ring(p,unit*.61,GOLD)
            diamond(p,unit*.37,c,true)
        "drink":pts=[[-.41,-1],[.41,-1],[.31,-.49],[.74,.13],[.63,.81],[0,1],[-.63,.81],[-.74,.13],[-.31,-.49],[-.41,-1]]
        "lock":
            ring(p,unit*.88,c)
            diamond(p,unit*.28,c,true)
        "jump":pts=[[-1,.3],[0,-.89],[1,.3],[0,-.24],[-1,.3]]
        "crouch":pts=[[-1,-.3],[0,.89],[1,-.3],[0,.24],[-1,-.3]]
        "next":
            line(p-Vector2(unit,4),p+Vector2(unit,-4),c,2)
            line(p+Vector2(unit,4),p-Vector2(unit,-4),c,2)
            line(p+Vector2(unit,-4),p+Vector2(unit*.54,-unit*.76),c,2)
        "pause":
            for i in [-1,0,1]:line(p+Vector2(-unit,i*unit*.62),p+Vector2(unit,i*unit*.62),c,2)
        "use":
            diamond(p,unit,c)
            ring(p,unit*.43,c)
    for i in range(1,pts.size()):
        line(p+Vector2(pts[i-1][0],pts[i-1][1])*unit,p+Vector2(pts[i][0],pts[i][1])*unit,c,2.2)
func touchpad():
    var w=size.x
    var h=size.y
    var p=g.controls.origin if g.controls.joystick!=-1 else Vector2(154,h-154)
    draw_circle(p,88,Color("10151e66"))
    ring(p,88,Color("dbbc8aa5"),2)
    ring(p,69,Color("dbbc8a76"))
    var knob=p+g.controls.stick*56
    draw_circle(knob,32,Color("ead5ac45"))
    ring(knob,32,Color("ffe6b7de"))
    touch={"hit":[Vector2(w-119,h-143),58],"heavy":[Vector2(w-102,h-269),43],"roll":[Vector2(w-244,h-99),45],
    "guard":[Vector2(w-247,h-208),42],"cast":[Vector2(w-362,h-142),41],"jump":[Vector2(w-211,h-322),35],
    "lock":[Vector2(w-91,h-382),35],"drink":[Vector2(315,h-103),36],"pause":[Vector2(w-79,68),34],"next":[Vector2(w-374,h-246),31],"crouch":[Vector2(308,h-206),31]}
    if g.nearest!="":touch.use=[Vector2(w*.5,h-97),36]
    g.controls.actions=touch
    for a in touch:
        var q=touch[a][0]
        var r=touch[a][1]
        draw_circle(q,r,Color("753a2dcc") if g.controls.down(a) else Color("0c111ca9"))
        ring(q,r,GOLD if a in ["hit","use","cast"] else Color("dbccb0ad"),1.8)
        ring(q,r-5,Color("efd7ad42"))
        glyph(a,q,r)
    label(str(g.d.flask),touch.drink[0]+Vector2(27,29),18)
    label(g.C.SPELLS[g.d.spell][0],touch.cast[0]+Vector2(0,61),15)
func _draw():
    if not g or not g.hero or g.mode!="play":return
    var w=size.x
    var h=size.y
    var player=g.hero
    var r=g.record
    var a=Vector2(73,72)
    draw_world()
    draw_circle(a,36,DARK)
    ring(a,34,GOLD,1.6)
    diamond(a,43)
    ring(a,24,Color("a76e42"))
    label(str(g.d.level),a+Vector2(0,8),23,PALE,true,true)
    meter(112,48,245,13,float(player.hp)/r.max_hp(),Color("a6363b"))
    meter(112,71,204,8,float(g.d.mp)/r.max_mp(),Color("4485ac"))
    meter(112,89,221,8,player.stamina/r.max_sp(),Color("799b62"))
    if player.posture>0:meter(112,104,150,4,player.posture/100,Color("dca767"))
    if player.shield>0:label("Égide  %.1f"%player.shield,Vector2(110,136),16,GOLD,false)
    if g.boss:
        var b=g.boss
        label(g.C.ZONES[g.d.zone].boss,Vector2(w*.5,44),22,PALE,true,true)
        meter(w*.5-231,60,462,10,b.hp/b.health,Color("9e3538"))
        meter(w*.5-120,77,240,4,b.posture/108,GOLD,false)
    if player.cooldown>0:meter(w*.5-53,h-57,106,4,1-player.cooldown/g.C.SPELLS[g.d.spell][2],Color("7cd6f8"))
    if g.controls.charge>0:meter(w*.5-67,h*.64,134,6,g.controls.charge/1.05,GOLD)
    if r.options.touch:touchpad()
    else:
        label("R   Elixir × %s      F   %s      T   Trocar magia"%[g.d.flask,g.C.SPELLS[g.d.spell][0]],Vector2(43,h-36),17,PALE,false)
        label("Diário  J      Mapa  M      Menu  Esc",Vector2(w-171,h-36),16)
    if g.nearest!="":
        var txt=g.PROMPT.get(g.nearest,"Colher flor")
        label(txt if r.options.touch else "[ E ]   "+txt,Vector2(w*.5,h-151 if r.options.touch else h-93),21,GOLD)
    if g.note_time>0:label(g.notice,Vector2(w*.5,h-187 if r.options.touch else h-143),18)
    if g.banner_time>0:
        var c=Color(PALE,clampf(g.banner_time*1.6,0,1))
        label(g.banner,Vector2(w*.5,h*.25),32,c,true,true)
        line(Vector2(w*.5-130,h*.25+15),Vector2(w*.5+130,h*.25+15),Color(GOLD,c.a),1)
