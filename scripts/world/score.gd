extends Node
var opts
var music=[]
var active=0
var current=""
var streams={}
var bed
var throb
var stopped=false
var pyre
func setup(options):
    opts=options
    for i in 4:
        var a=AudioStreamPlayer.new()
        add_child(a)
        music.append(a)
        a.volume_db=-65
    bed=music[2]
    throb=music[3]
    pyre=AudioStreamPlayer3D.new()
    add_child(pyre)
    pyre.max_distance=10
    pyre.unit_size=2
    pyre.position=Vector3(-2.76,1,19.8)
    background(pyre,"pyre")
func clip(key):
    if not streams.has(key):
        streams[key]=load("res://assets/audio/"+key+".ogg")
    return streams[key]
func background(p,key):
    p.stream=clip(key)
    p.stream.loop=true
    p.play()
func song(i,boss=false):
    var next=("duel" if boss else "land")+str(i)
    if next==current:return
    current=next
    active=1-active
    background(music[active],next)
    music[active].volume_db=-55
    background(bed,"rain" if i in [1,3] else "wind")
    background(throb,"duel"+str(min(i,5)))
func update(delta,fight):
    if stopped:return
    pyre.volume_db=linear_to_db(maxf(opts.sound*.6,.0001))
    for i in 4:
        var v=[0.0,0.0,opts.sound*.3,opts.music*.34 if fight and current.begins_with("land") else 0.0]
        v[active]=opts.music*.78
        var a=music[i]
        a.volume_db=move_toward(a.volume_db,linear_to_db(max(.0001,v[i])),delta*32)
func play(key,where=null,volume=1.0):
    if opts.sound<.01 or get_child_count()>26:return
    var p
    if where!=null:
        p=AudioStreamPlayer3D.new()
        p.unit_size=5
        p.max_distance=26
        p.position=where
    else:p=AudioStreamPlayer.new()
    add_child(p)
    p.stream=clip(key)
    p.volume_db=linear_to_db(opts.sound*volume)
    p.pitch_scale=randf_range(.92,1.08)
    p.finished.connect(p.queue_free)
    p.play()
func shutdown():
    stopped=true
    for p in get_children():
        p.stop()
        p.stream=null
    streams.clear()
