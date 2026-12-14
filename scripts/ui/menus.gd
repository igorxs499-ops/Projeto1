extends Control
const C=preload("res://resources/chronicle.gd")
const SERIF=preload("res://assets/ui/Cinzel.ttf")
const GOLD=Color("dfba7e")
const PAPER=Color("f0e8d9")
const MUTE=Color("bfb9ac")
const INK=Color("0d131bed")
var g
var r
var d
var origin="title"
var slot=0
var job=0
var look=[0,2,0,0,0,0,0]
var new_slot=true
var panel
var msg
var paths=[]
var selected=0
var focus
var page=""
var map=false
var modal=false
var offset=Vector2.ZERO
var last_size=Vector2.ZERO
var fade
var track
var info=""
func setup(game):
    g=game
    r=g.record
    set_anchors_and_offsets_preset(PRESET_FULL_RECT)
    resized.connect(resize)
func resize():
    if panel and is_instance_valid(panel):
        offset=(size-Vector2(1280,720))*.5
        panel.position=offset
func style(fill,edge):
    var box=StyleBoxFlat.new()
    box.bg_color=fill
    box.border_color=edge
    box.set_border_width_all(1)
    box.set_corner_radius_all(3)
    box.content_margin_left=9
    box.content_margin_right=9
    return box
func text_at(txt,x,y,w,h=40,sz=19,color=PAPER,fancy=false,align=0):
    var node=Label.new()
    node.text=str(txt)
    node.position=Vector2(x,y)
    node.size=Vector2(w,h)
    node.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    node.horizontal_alignment=align
    node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    node.add_theme_font_size_override("font_size",sz)
    node.add_theme_color_override("font_color",color)
    node.add_theme_color_override("font_shadow_color",Color(0,0,0,.86))
    node.add_theme_constant_override("shadow_offset_y",2)
    if fancy:node.add_theme_font_override("font",SERIF)
    panel.add_child(node)
    return node
func button(s,x,y,w,fn,primary=false,h=52,sz=18,enabled=true):
    var b=Button.new()
    b.text=str(s)
    b.position=Vector2(x,y)
    b.size=Vector2(w,h)
    b.add_theme_font_size_override("font_size",sz)
    b.add_theme_color_override("font_color",Color("211b18") if primary else PAPER)
    b.add_theme_color_override("font_hover_color",Color("ffebba"))
    b.add_theme_color_override("font_focus_color",Color("201911") if primary else PAPER)
    b.add_theme_color_override("font_disabled_color",Color("928c87"))
    b.add_theme_color_override("font_pressed_color",GOLD)
    b.add_theme_stylebox_override("normal",style(GOLD if primary else Color("18222dee"),GOLD if primary else Color("947b596e")))
    b.add_theme_stylebox_override("hover",style(Color("464039"),GOLD))
    b.add_theme_stylebox_override("pressed",style(Color("48252a"),PAPER))
    b.add_theme_stylebox_override("focus",style(Color.TRANSPARENT,Color("ffe0a2")))
    b.add_theme_stylebox_override("disabled",style(Color("10151ca6"),Color("7264486b")))
    b.disabled=not enabled
    panel.add_child(b)
    if enabled:
        if focus==null:focus=b
        b.pressed.connect(func():
            g.audio.play("peal7",null,.23)
            fn.call())
    return b
func nav(s,x,y,w,key,primary=false):return button(s,x,y,w,g.open.bind(key),primary)
func base(name,sub=""):
    text_at(name,153,82,961,57,34,GOLD,true)
    if sub!="":text_at(sub,155,145,975,52,18,MUTE)
func close_btn(to="play"):
    nav("Voltar",931,577,192,to)
func message(s):
    if msg:msg.text=s
func refresh(txt=""):
    show_page(page,false)
    message(txt)
func back():
    match page:
        "title","loading":return
        "prologue","encounter","victory","page","npc","rest","pause","choice","ending":g.open("play")
        "death":g.revive()
        "slots":g.open("title")
        "create","overwrite":g.open("slots")
        "settings","help":g.open(origin)
        "trade":g.open("npc")
        "read":g.open("book")
        _:g.open("pause")
func show_page(key,animate=true):
    if panel:
        remove_child(panel)
        panel.queue_free()
    page=key
    visible=key!="play"
    panel=Control.new()
    add_child(panel)
    panel.size=Vector2(1280,720)
    resize()
    if not visible:return
    focus=null
    msg=null
    d=r.d
    map=false
    modal=page not in ["title","create","slots","loading"]
    if animate:
        panel.modulate.a=.13
        panel.create_tween().tween_property(panel,"modulate:a",1,.17)
    var i=d.zone
    var z=C.ZONES[i]
    if modal:msg=text_at("",156,578,743,52,17,GOLD)
    match key:
        "title":
            origin="title"
            text_at("V A E L T H O R N      /      I",100,75,500,32,16,GOLD)
            text_at("Ashen",93,126,620,94,83,PAPER,true)
            text_at("Requiem",91,207,642,102,89,PAPER,true)
            text_at("O   P A C T O   D A S   C I N Z A S",101,322,550,37,17,GOLD)
            button("Nova jornada",104,403,345,choose_slots.bind(true),true,59,21)
            button("Continuar",104,473,345,choose_slots.bind(false),false,55,19,r.peek(0)!={} or r.peek(1)!={} or r.peek(2)!={})
            nav("Opções",104,539,166,"settings")
            nav("Controles",282,539,167,"help")
            text_at("EDIÇÃO DE TESTE    ·    0.1",104,641,410,25,14,MUTE)
        "slots":
            text_at("Nova jornada" if new_slot else "Continuar",90,105,638,76,43,GOLD,true)
            for n in 3:
                var data=r.peek(n)
                var txt="Vazio" if not data else "%s   ·   Nível %d   ·   %s"%[C.CLASSES[data.job],data.level,C.ZONES[data.zone].name]
                button("0%d      %s"%[n+1,txt],91,213+n*94,580,select_slot.bind(n),false,76,17,new_slot or not data.is_empty())
            nav("Voltar",91,539,192,"title")
        "overwrite":
            base("Reescrever a jornada")
            text_at("Um novo personagem ocupará o espaço %d. A jornada atual será substituída ao iniciar."%(slot+1),155,213,864,138,24)
            button("Criar personagem",155,433,357,create,true)
            close_btn("slots")
        "create":
            text_at("Quem desperta?",87,40,600,69,38,GOLD,true)
            for j in 3:button(C.CLASSES[j],88+j*174,130,162,change_job.bind(j),job==j)
            text_at(["Defesa e vigor","Força e golpes pesados","Magia e recuperação"][job]+"   ·   "+C.WEAPONS[job].name,90,190,624,48,18)
            var categories=["Porte","Cabelo","Pele","Olhos","Cor do cabelo","Rosto","Manto"]
            var values=[["Masculino","Feminino"],["Curto","Longo","Elmo"],["Claro","Cobre","Ébano"],["Gelo","Âmbar","Jade"],["Escuro","Acobreado","Prata"],["Angular","Oval"],["Carmim","Anil","Ametista","Musgo"]]
            for j in 7:
                text_at(categories[j],93,228+j*51,189,47,18,MUTE)
                button("‹      "+values[j][look[j]]+"      ›",292,228+j*51,305,change_look.bind(j),false,45,17)
            nav("Voltar",88,596,167,"slots")
            button("Despertar",269,596,329,g.begin_session.bind(slot,job,look),true,57,21)
        "pause":
            origin="pause"
            base("Vigília",z.name+"    /    "+C.CLASSES[d.job]+"   ·   Nível %d   ·   %d óbolos"%[d.level,d.coin])
            var entries=["Retomar","Equipamento","Atributos","Habilidades","Magias","Diário","Mapa","Controles","Opções"]
            var keys=["play","bag","stats","tree","spells","book","map","help","settings"]
            for n in entries.size():nav(entries[n],155+n%3*327,221+int(n/3)*78,310,keys[n],n==0)
            button("Salvar jornada",155,484,310,manual,true)
            button("Menu principal",482,484,310,g.title)
            if not OS.has_feature("mobile"):button("Salvar e sair",809,484,310,quit_game)
            message(r.mission())
        "settings":settings()
        "help":
            base("Comandos","No celular, arraste à esquerda para andar e à direita para olhar. Leve o direcional até a borda para correr.")
            var rows=["Mover e olhar     WASD + mouse      /      analógicos","Atacar    botão esquerdo ou K      /      X       •       Forte    segure e solte H      /      Y","Defender e aparar    botão direito ou B      /      LB       •       Esquiva    espaço      /      B",
            "Interagir    E  /  A      •      Focar    Q  /  R3      •      Pular    V  /  direcional ↓      •      Agachar    C","Magia    F  /  RB      •      Trocar    T  /  direcional →      •      Elixir    R  /  direcional ↑",
            "Correr    Shift  /  L3      •      Diário    J      •      Mapa    M      •      Inventário    I      •      Pausa    Esc  /  Start"]
            for n in rows.size():text_at(rows[n],155,220+52*n,968,48,18)
            message("Apare quando o círculo de ataque estiver fechando. Ataque logo em seguida.")
            close_btn(origin)
        "loading":
            text_at(C.ZONES[d.zone].name,0,272,1280,82,40,GOLD,true,1)
            text_at("Atravessando o véu…",0,374,1280,54,19,PAPER,false,1)
        "bag","stats","tree","spells","trade":inventory()
        "map":atlas()
        "book":
            base("Diário de cinzas",r.mission())
            for n in 6:
                var txt=C.ZONES[n].name if n in d.seen else "Região desconhecida"
                if n in d.boss:txt+="   ·   "+C.ZONES[n].drop
                button(txt,155,201+n*59,617,read_page.bind(n),false,49,17,n in d.page)
            text_at("Cinzas devolvidas   %d\nVigias da Coroa   %d\n\nBusque inscrições nas lápides e cinzas entre os túmulos. As páginas encontradas ficam disponíveis aqui."%[d.grace,d.guard],814,212,299,303,18)
            close_btn("pause")
        "page","read":
            var v=C.ZONES[selected if key=="read" else i]
            story(v.name,"Inscrição recuperada",v.page)
            nav("Fechar",155,517,264,"book" if key=="read" else "play",true)
        "prologue":
            story("O pacto das cinzas","Santuário dos sem-nome","Seis reis partiram a Chama Primordial para viver eternamente. Desde então, os mortos acordam antes do sol.\n\nVocê desperta com uma dívida gravada na pele e uma lembrança de sinos. Junto ao arco em ruínas, uma mulher chama por você.")
            nav("Erguer-se",155,516,252,"play",true)
            nav("Ver comandos",428,516,232,"tutorial")
        "tutorial":
            origin="prologue"
            g.open("help")
            return
        "npc":
            story(z.npc,z.name,z.voice+"\n\n"+(z.ask if i not in d.side else ("A terra guardará os nomes. A minha porta estará sempre aberta." if i in d.get("given",[]) else "Os Vigias já levaram a urna. Hoje a vila está quieta.")))
            if i in d.ashes:
                button("Devolver cinzas",155,497,215,g.decide.bind(true),true)
                button("Vender aos Vigias",381,497,222,g.decide.bind(false))
            nav("Comércio",619,497,212,"trade")
            nav("Partir",848,497,239,"play")
            message("Traga as cinzas do cemitério para decidir seu destino." if i not in d.side and i not in d.ashes else "Cada escolha altera a reputação da sua jornada.")
        "rest":
            base("Santuário","Vida, mana e vigor restaurados. Você recebe até três cargas de elixir.")
            text_at("O fogo que você acende aqui também queima nos santuários já visitados.",155,210,826,85,23)
            nav("Viajar",155,364,251,"map",true)
            nav("Aprimorar",423,364,251,"bag")
            nav("Habilidades",692,364,251,"tree")
            close_btn()
            message("Progresso salvo automaticamente no santuário.")
        "encounter":
            story(z.boss,"Fragmento %d de 6     /     %s"%[i+1,z.name],z.intro+"\n\n"+("Fraqueza revelada   ·   "+C.SPELLS[z.weak][0] if i in d.page else "O círculo sobre a criatura anuncia o ataque. Defenda-se ou role para escapar."))
            nav("Enfrentar",155,510,245,"play",true)
        "victory":
            story("Fragmento recuperado",z.drop+"   ·   +5 de vida máxima   ·   "+C.GIFTS[i],z.reward+"\n\nO altar ao fundo da arena voltou a arder.")
            nav("Prosseguir",155,510,245,"play",true)
        "death":
            story("A chama vacila",z.name,"O santuário ainda se lembra de você. Os fragmentos e as conquistas permanecem. A travessia custa até cinco óbolos.")
            button("Renascer",155,513,246,g.revive,true)
            button("Menu principal",420,513,246,g.title)
        "choice":
            base("O preço da manhã","Você reuniu os seis fragmentos. Que destino terá a Chama?")
            for n in 3:button(["Libertar os mortos","Ocupar o trono","Repartir a Chama"][n],156,232+84*n,463,g.ending.bind(n),n==0,64,21,n!=2 or d.grace>=3)
            text_at("Memória das aldeias    %d / 3\n\nDevolva cinzas a três aldeias para que elas possam guardar a luz."%d.grace,685,240,376,218,20)
            close_btn()
        "ending":
            story(C.ENDINGS[d.end][0],"Fim da jornada  ·  Vaelthorn",C.ENDINGS[d.end][1])
            nav("Continuar explorando",155,510,287,"play",true)
            button("Menu principal",461,510,248,g.title)
    if focus and not Input.get_connected_joypads().is_empty():focus.grab_focus()
    queue_redraw()
func story(head,sub,body):
    base(head,sub)
    text_at(body,155,204,931,255,22)
func choose_slots(value):
    new_slot=value
    g.open("slots")
func select_slot(n):
    slot=n
    if not new_slot:g.resume_slot(n)
    elif not r.peek(n).is_empty():g.open("overwrite")
    else:create()
func create():
    g.open("create")
    g.preview_look(look,job)
func change_look(j):
    look[j]=(look[j]+1)%[2,3,3,3,3,2,4][j]
    if j==0:look[5]=look[0]
    if j in [2,3,4,5] and look[1]==2:look[1]=0
    g.preview_look(look,job)
    refresh()
func change_job(index):
    job=index
    g.preview_look(look,job)
    refresh()
func manual():
    message("Jornada salva no espaço "+str(r.slot+1) if g.save_game() else "Não foi possível salvar")
func quit_game():
    if g.save_game():g.quit_game()
func read_page(n):
    selected=n
    g.open("read")
func settings():
    var o=r.options
    base("Opções","As preferências ficam gravadas neste dispositivo.")
    var keys=["sound","music","sense","detail","scale","weather","touch"]
    var titles=["Efeitos sonoros","Música","Sensibilidade","Qualidade","Resolução 3D","Clima","Controles de toque"]
    for i in 7:
        var val=o[keys[i]]
        var txt=""
        if i<3 or i==4:txt=str(roundi(val*100))+"%"
        elif i==3:txt=["Leve","Equilibrada","Alta"][val]
        else:txt="Ativado" if val else "Desativado"
        var x=155+int(i/4)*493
        var y=207+(i%4)*87
        text_at(titles[i],x,y,415,27,17,MUTE)
        button("−",x,y+29,77,option.bind(keys[i],-1),false,48,23)
        text_at(txt,x+90,y+29,205,48,18,PAPER,false,1)
        button("+",x+303,y+29,77,option.bind(keys[i],1),false,48,22)
    close_btn(origin)
func option(k,sign_v):
    var o=r.options
    match k:
        "touch","weather":o[k]=not o[k]
        "detail":o[k]=clampi(o[k]+sign_v,0,2)
        _:o[k]=clampf(o[k]+sign_v*.1,.5 if k=="scale" else (.2 if k=="sense" else 0),2 if k=="sense" else 1)
    if OS.has_feature("mobile") and not o.touch and Input.get_connected_joypads().is_empty():o.touch=true
    g.level.apply_quality()
    r.prefs()
    refresh()
func inventory():
    var w=d.weapon
    var title={"bag":"Equipamento","stats":"Atributos","tree":"Habilidades","spells":"Grimório","trade":"Comércio"}[page]
    var sub="%d óbolos     /     %d minérios     /     %d flores     /     %d elixires"%[d.coin,d.ore,d.bloom,d.flask]
    if page=="stats":sub="Nível %d    ·    %d / %d de experiência    ·    %d pontos disponíveis"%[d.level,d.xp,r.need(),d.points]
    if page=="tree":sub="%d pontos de habilidade    ·    Desbloqueie a primeira fileira para avançar no mesmo ramo."%d.stars
    if page=="spells":sub="Selecionada   ·   "+C.SPELLS[d.spell][0]+"      /      "+C.SPELLS[d.spell][4]
    base(title,sub)
    match page:
        "stats":
            for n in 7:
                var x=156+int(n/4)*488
                var y=227+n%4*76
                text_at(C.STATS[n]+"    "+str(d.stats[n]),x,y,290,50,21)
                button("+",x+292,y,96,upgrade.bind("stat",n),false,50,23,d.points>0)
            message("Vida %d     Mana %d     Vigor %d     Ataque %d"%[r.max_hp(),r.max_mp(),r.max_sp(),r.damage()])
        "tree":
            for n in 6:
                var txt=("✓  " if n in d.skill else "")+C.TALENTS[n]
                button(txt,155+n%3*327,241+int(n/3)*146,311,upgrade.bind("skill",n),n in d.skill,78,16,n not in d.skill and d.stars>0 and (n<3 or n-3 in d.skill))
        "spells":
            for n in 8:
                var s=C.SPELLS[n]
                button(s[0]+"    /    %d mana"%s[1],156+int(n/4)*491,213+n%4*83,454,upgrade.bind("spell",n),d.spell==n,54)
        "bag","trade":
            var trade=page=="trade"
            for n in 3:
                var obj=C.WEAPONS[n]
                var owned=n in d.owned
                var label=obj.name+"  +"+str(d.forge[n])
                if not owned:label+="  ·  "+("Comprar por %d"%price(n) if trade else "Na loja")
                button(label,155,209+n*74,471,upgrade.bind("equip",n),n==w,55,18,owned or trade)
            var item=C.WEAPONS[w]
            var rune="Nenhum" if d.rune[w]<0 else C.SPELLS[d.rune[w]][0]
            text_at(item.rarity+"    ·    Peso %d\nAtaque %d    ·    Alcance %.2f m\nCusto %d de vigor    ·    %.2f s\nEncanto    %s"%[item.mass,r.damage(),item.reach,item.cost,item.time,rune],663,205,460,187,19)
            if trade:
                button("Elixir  ·  12 óbolos",155,452,284,upgrade.bind("buy",0))
                button("Minério  ·  15 óbolos",455,452,286,upgrade.bind("ore",0))
                button("Vender flor  ·  +8",757,452,315,upgrade.bind("sell",0))
            else:
                button("Forjar  ·  %d minério(s)"%(d.forge[w]+1),155,445,293,upgrade.bind("forge",w),false,54,17,d.forge[w]<5)
                button("Encantar  ·  2 minérios",466,445,296,upgrade.bind("rune",w))
                button("Criar elixir  ·  1 flor",780,445,309,upgrade.bind("craft",0))
                message("Encantar aplica a magia selecionada no grimório, exceto Prece e Égide.")
    close_btn("npc" if page=="trade" else "pause")
func price(n):return maxi(22,44+4*n-d.guard*4)
func upgrade(cmd,n):
    var cost={"buy":12,"ore":15,"equip":0 if n in d.owned else price(n)}.get(cmd,0)
    var metal={"rune":2,"forge":d.forge[d.weapon]+1}.get(cmd,0)
    if d.coin<cost or d.ore<metal or (cmd in ["craft","sell"] and d.bloom<=0):
        message("Recursos insuficientes.")
        return
    if cmd=="rune" and d.spell>=6:
        message("Escolha uma magia ofensiva no grimório para encantar.")
        return
    d.coin-=cost
    d.ore-=metal
    match cmd:
        "buy":d.flask+=1
        "ore":d.ore+=1
        "equip":
            if n not in d.owned:d.owned.append(n)
            d.weapon=n
            g.hero.equip(n)
        "craft":
            d.bloom-=1
            d.flask+=1
        "sell":
            d.bloom-=1
            d.coin+=8
        "forge":d.forge[n]+=1
        "rune":d.rune[n]=d.spell
        "spell":d.spell=n
        "stat":
            d.stats[n]+=1
            d.points-=1
        "skill":
            d.stars-=1
            d.skill.append(n)
    g.save_game()
    refresh("Alteração salva." if cmd not in ["stat","spell"] else "")
func atlas():
    map=true
    base("Mapa de Vaelthorn","Viaje entre santuários já visitados, fora de combate.")
    for n in 6:
        var obj=C.ZONES[n]
        button(obj.name if n in d.seen else "Desconhecido",153,201+n*59,445,g.switch_zone.bind(n),n==d.zone,48,17,n in d.seen and not g.fought and not g.boss)
    message("Branco  ·  você      Ouro  ·  objetivo      Azul  ·  santuário      Vermelho  ·  inimigo")
    close_btn("pause")
func draw_map():
    var start=offset+Vector2(844,377)
    var scale_map=5.2
    var area=Rect2(start-Vector2(21,35)*scale_map,Vector2(42,63)*scale_map)
    draw_rect(area,Color("212932"))
    for a in g.level.obstacles:draw_rect(Rect2(start+a.position*scale_map,a.size*scale_map),Color("716350"))
    draw_rect(area,GOLD,false,1)
    draw_line(start+Vector2(0,24)*scale_map,start-Vector2(0,33)*scale_map,Color("a18f6244"),10)
    var dest=g.hud.aim()
    for k in g.level.points:
        var p=g.level.points[k]
        draw_circle(start+Vector2(p.x,p.z)*scale_map,6 if k==dest else 3,GOLD if k==dest else (Color.SKY_BLUE if k=="rest" else MUTE))
    for e in g.enemies:
        if e.hp>0:draw_circle(start+Vector2(e.position.x,e.position.z)*scale_map,5 if e.boss else 3,Color("df6459"))
    var pos=g.hero.position
    draw_circle(start+Vector2(pos.x,pos.z)*scale_map,5,Color.WHITE)
func _draw():
    if page=="play":return
    var rect=Rect2(Vector2.ZERO,size)
    if page=="loading":
        draw_rect(rect,Color("090f18"))
        return
    if not modal:
        var end=offset.x+924
        var dark=Color(.02,.034,.057,.955)
        var clear=Color(.02,.034,.057,0)
        draw_rect(Rect2(0,0,end*.31,size.y),dark)
        draw_polygon(PackedVector2Array([Vector2(end*.31,0),Vector2(end,0),Vector2(end,size.y),Vector2(end*.31,size.y)]),PackedColorArray([dark,clear,clear,dark]))
        if page=="title":
            draw_line(offset+Vector2(100,114),offset+Vector2(539,114),GOLD,.9)
            draw_circle(offset+Vector2(541,114),3,GOLD)
        return
    draw_rect(rect,Color("03070d9e"))
    var a=Rect2(offset+Vector2(94,46),Vector2(1092,625))
    draw_rect(a,INK)
    draw_rect(a,Color("8c724f"),false,1)
    draw_rect(a.grow(-8),Color("8c724f66"),false,1)
    draw_line(offset+Vector2(154,144),offset+Vector2(1120,144),Color("c7ad7d80"),1)
    for p in [a.position,a.end,a.position+Vector2(a.size.x,0),a.position+Vector2(0,a.size.y)]:
        draw_colored_polygon(PackedVector2Array([p+Vector2(0,-7),p+Vector2(7,0),p+Vector2(0,7),p+Vector2(-7,0)]),GOLD)
    if page=="tree":
        for i in 3:
            var p=offset+Vector2(310+i*327,317)
            draw_line(p,p+Vector2(0,70),GOLD,1.7)
    if map:draw_map()
