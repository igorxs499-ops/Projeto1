extends SceneTree
func _initialize():call_deferred("run")
func run():
    var g=load("res://scenes/requiem.tscn").instantiate()
    root.add_child(g)
    current_scene=g
    g.is_test=true
    g.record.options.touch=true
    g.record.options.detail=1
    g.record.options.scale=.8
    g.assemble()
    g.open("play")
    for n in 5:await RenderingServer.frame_post_draw
    var frame_ms=[]
    var stamp=Time.get_ticks_usec()
    for n in 24:
        g.controls.stick=Vector2.UP*.65
        g.advance(1.0/60)
        await RenderingServer.frame_post_draw
        var t=Time.get_ticks_usec()
        frame_ms.append((t-stamp)/1000.0)
        stamp=t
    frame_ms.sort()
    print("FRAME_SAMPLE device=",RenderingServer.get_video_adapter_name()," size=",root.size," scale=",root.scaling_3d_scale," count=",frame_ms.size()," mean_fps=",24000.0/frame_ms.reduce(func(a,b):return a+b)," p50_ms=",frame_ms[12]," p95_ms=",frame_ms[22])
    g.audio.shutdown()
    await create_timer(.4).timeout
    quit()
