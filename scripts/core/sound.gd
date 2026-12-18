class_name Sound
extends Node3D

var voices: Array[AudioStreamPlayer3D] = []
var cursor := 0
const SAMPLES := {"passo":preload("res://assets/audio/passo.wav"),"corte":preload("res://assets/audio/corte.wav"),"eco":preload("res://assets/audio/eco.wav"),"impacto":preload("res://assets/audio/impacto.wav")}

func _ready() -> void:
	for i: int in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 26
		p.unit_size = 4
		add_child(p)
		voices.append(p)
	if AudioServer.get_driver_name() == "Dummy":
		return
	var wind := AudioStreamPlayer.new()
	wind.stream = preload("res://assets/audio/vento.wav")
	wind.volume_db = -19
	add_child(wind)
	wind.finished.connect(wind.play)
	wind.play()

func play_at(cue: String, pos: Vector3) -> void:
	if AudioServer.get_driver_name() == "Dummy":
		return
	var p := voices[cursor]
	cursor = (cursor+1)%voices.size()
	p.stream = SAMPLES[cue]
	p.volume_db = -16 if cue == "passo" else -5
	p.pitch_scale = randf_range(.91,1.07)
	p.global_position = pos
	p.play()
