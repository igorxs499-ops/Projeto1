extends RefCounted
const C=preload("res://resources/chronicle.gd")
const FORMAT=2
var slot=0
var d={}
var options={"music":0.58,"sound":0.76,"sense":1.0,"detail":1 if OS.has_feature("mobile") else 2,"touch":OS.has_feature("mobile"),"scale":0.8 if OS.has_feature("mobile") else 1.0,"weather":true}
func _init():
    options.merge(read_safe("prefs"),true)

func start(index,job,look):
    slot=index
    d={"job":job,"look":look.duplicate(),"level":1,"xp":0,"points":0,"stars":0,"stats":C.START[job].duplicate(),
    "skill":[],"weapon":job,"owned":[job],"forge":[0,0,0],"rune":[-1,-1,-1],"spell":0,"coin":18,"flask":4,"ore":0,"bloom":0,
    "zone":0,"seen":[0],"boss":[],"relic":[],"chest":[],"page":[],"talk":[],"side":[],"ashes":[],"grace":0,"guard":0,"dead":[],"herbs":[],
    "pos":[0,0.1,22],"yaw":0.0,"hp":0.0,"mp":0.0,"end":-1,"time":0.0}
    d.hp=max_hp()
    d.mp=max_mp()

func max_hp():return 90+int(d.stats[0])*10+(25 if 1 in d.skill else 0)+5*d.boss.size()+(20 if 5 in d.boss else 0)
func max_mp():return 55+int(d.stats[3])*8+(20 if 2 in d.boss else 0)+(25 if 2 in d.skill else 0)
func max_sp():return 82+int(d.stats[5])*6+(12 if 0 in d.boss else 0)+(20 if 0 in d.skill else 0)
func need():return 64+d.level*26
func gain(x):
    d.xp+=x
    var up=false
    while d.xp>=need():
        d.xp-=need()
        d.level+=1
        d.points+=2
        d.stars+=1
        d.hp=max_hp()
        d.mp=max_mp()
        up=true
    return up
func damage():
    var w=d.weapon
    return C.WEAPONS[w].power+(8 if 1 in d.boss else 0)+d.stats[1]*1.55+d.stats[2]+d.forge[w]*6+(d.stats[3] if w==2 else 0)
func mission():
    var i=d.zone
    if i in d.boss:return "Toque o altar além da arena"
    if i not in d.talk and i not in d.relic:return "Fale com "+C.ZONES[i].npc.get_slice(",",0)
    if i not in d.relic:return "Encontre  ·  "+C.ZONES[i].key
    return "Atravesse o portão e vença o guardião"

func write_safe(name,data):
    var path="user://"+name+".json"
    var temp=path+".tmp"
    var f=FileAccess.open(temp,FileAccess.WRITE)
    if not f:return false
    var raw=JSON.stringify(data)
    f.store_string(JSON.stringify({"version":FORMAT,"payload":raw,"sha256":raw.sha256_text()}))
    f.flush()
    var ok=f.get_error()==OK
    f.close()
    if not ok or decode(temp).is_empty():return false
    if not decode(path).is_empty():
        if DirAccess.rename_absolute(path,path+".bak")!=OK:return false
    return DirAccess.rename_absolute(temp,path)==OK
func decode(path):
    if not FileAccess.file_exists(path):return {}
    var doc=JSON.new()
    if doc.parse(FileAccess.get_file_as_string(path))!=OK:return {}
    var pack=doc.data
    if typeof(pack)!=TYPE_DICTIONARY or pack.get("version")!=FORMAT:return {}
    var raw=pack.get("payload","")
    if typeof(raw)!=TYPE_STRING or raw.sha256_text()!=pack.get("sha256"):return {}
    var payload=JSON.new()
    if payload.parse(raw)!=OK:return {}
    var parsed=payload.data
    if typeof(parsed)!=TYPE_DICTIONARY:return {}
    # JSON representa inteiros como float. Normalizar índices e IDs de inventário.
    for k in parsed:
        if typeof(parsed[k])==TYPE_FLOAT and parsed[k]==int(parsed[k]):parsed[k]=int(parsed[k])
        if parsed[k] is Array:
            for i in parsed[k].size():
                if typeof(parsed[k][i])==TYPE_FLOAT and parsed[k][i]==int(parsed[k][i]):parsed[k][i]=int(parsed[k][i])
    return parsed
func read_safe(key):
    var path="user://"+key+".json"
    for ext in ["",".tmp",".bak"]:
        var data=decode(path+ext)
        if not data.is_empty():return data
    return {}
func peek(i):return read_safe("vigilia"+str(i))
func save():return write_safe("vigilia"+str(slot),d)
func prefs():return write_safe("prefs",options)
