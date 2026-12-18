class_name Gauge
extends RefCounted

var times := PackedFloat32Array()
var draws := PackedInt32Array()
var triangles := PackedInt32Array()
var peak := 0.0
var vram := 0.0
var start := 0
var last := 0
var duration := 0.0
var warmup := -1.0
var measured := 0.0
var cpu_process_ms := 0.0

func tick() -> float:
	var now := Time.get_ticks_usec()
	if last == 0:
		start = now
		last = now
		return 0.0
	var ms := (now - last) * 0.001
	last = now
	duration = (last - start) * 0.000001
	if warmup < 0:
		if duration >= 2.0:
			warmup = duration
		return ms
	if duration > warmup:
		measured = duration - warmup
		times.append(ms)
		draws.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		triangles.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		peak = maxf(peak, Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0)
		vram = maxf(vram, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0)
		cpu_process_ms += Performance.get_monitor(Performance.TIME_PROCESS)*1000.0
	return ms

func report(q: Quality, size: Vector2i) -> Dictionary:
	if times.is_empty():
		return {}
	var ordered := times.duplicate()
	ordered.sort()
	var seconds := 0.0
	var slow := 0
	for t: float in ordered:
		seconds += t/1000
		slow += int(t > 1000.0/int(q.get_value(11)))
	var n := times.size()
	return {"utc":Time.get_datetime_string_from_system(true),"device":OS.get_model_name(),"os":OS.get_name(),
		"godot":Engine.get_version_info().string,"adapter":RenderingServer.get_video_adapter_name(),
		"renderer":RenderingServer.get_current_rendering_method(),"window":str(size),
		"profile":q.NAMES[q.index],"options":q.choices,"adaptive":q.adaptive,"final_scale":q.percent(),
		"samples":n,"measured_s":seconds,"warmup_s":warmup,"fps":n/seconds,"over_budget":slow,
		"p50_ms":ordered[ceili(n*.50)-1],"p95_ms":ordered[ceili(n*.95)-1],"p99_ms":ordered[ceili(n*.99)-1],
		"max_ms":ordered[-1],"max_draws":Array(draws).max(),"max_primitives":Array(triangles).max(),
		"peak_static_mib":peak,"peak_video_mib":vram,"mean_process_monitor_ms":cpu_process_ms/n}
