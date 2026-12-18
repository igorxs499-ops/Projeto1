class_name Quality
extends RefCounted

signal changed
const NAMES := ["Econômico","Baixo","Médio","Alto","Ultra","Cinematográfico"]
const KEYS := ["Escala 3D","Texturas","Sombras","Visão","Vegetação","Partículas","Reflexos","Água","Luz local","MSAA","Pós-processamento","Limite de FPS"]
const OPTIONS := [[50,60,70,80,90,100,110,120],["Suaves","Nítidas","Detalhadas"],["Não","Próximas","Médias","Distantes"],[65,95,140,215,300],[25,45,65,85,100],[0,60,150,260,450],["Não","Céu"],["Estática","Corrente","Ondas"],[0,2,4,6],["Não","2×","4×","8×"],["Linear","Filme","ACES"],[30,45,60,90,120]]
# Índices das opções declaradas acima, inclusive escala e teto de FPS.
const PRESETS := [
	[0,0,0,0,0,0,0,0,0,0,0,0],
	[1,0,1,1,1,1,0,1,1,0,1,0],
	[2,1,1,2,2,2,1,1,1,0,1,2],
	[3,1,2,3,3,3,1,2,2,1,1,2],
	[5,2,3,4,4,4,1,2,3,2,2,2],
	[6,2,3,4,4,4,1,2,3,2,2,0]]
var index := 2
var choices: Array = PRESETS[2].duplicate()
var adaptive := false
var scale_delta := 0
var elapsed := 0.0
var count := 0
var sensitivity := 1.0
var touch_scale := 1.0
var opacity := 0.86
var raise_pad := 0

func select(i: int) -> void:
	if i < 0 or i >= NAMES.size():
		return
	index = i
	choices = PRESETS[i].duplicate()
	reset()

func cycle(k: int) -> void:
	choices[k] = (int(choices[k])+1) % OPTIONS[k].size()
	reset()

func reset() -> void:
	scale_delta = 0
	count = 0
	elapsed = 0.0
	changed.emit()

func get_value(k: int) -> Variant:
	return OPTIONS[k][choices[k]]

func percent() -> int:
	return int(get_value(0)) + scale_delta

func apply(vp: Viewport) -> void:
	vp.scaling_3d_scale = percent() / 100.0
	vp.msaa_3d = choices[9]
	vp.texture_mipmap_bias = [1.0,0.0,-0.35][choices[1]]
	Engine.max_fps = get_value(11)

func sample(dt: float) -> void:
	if not adaptive or dt <= 0:
		return
	elapsed += dt
	count += 1
	if elapsed < 3.0:
		return
	var ratio: float = elapsed * int(get_value(11)) / count
	var next := clampi(scale_delta + (-5 if ratio > 1.12 else (5 if ratio < 1.035 else 0)), 50-int(get_value(0)), 0)
	count = 0
	elapsed = 0
	if next != scale_delta:
		scale_delta = next
		changed.emit()

func persist() -> Error:
	var f := ConfigFile.new()
	for k: String in ["index","choices","adaptive","sensitivity","touch_scale","opacity","raise_pad"]:
		f.set_value("video",k,get(k))
	return f.save("user://video.cfg")

func read() -> void:
	var f := ConfigFile.new()
	if f.load("user://video.cfg") != OK:
		return
	var c: Variant = f.get_value("video","choices",[])
	var i: Variant = f.get_value("video","index",-1)
	if not i is int or i not in range(6) or not c is Array or c.size() != KEYS.size():
		return
	for k: int in c.size():
		if not c[k] is int or c[k] not in range(OPTIONS[k].size()):
			return
	index = i
	choices = c
	raise_pad = 68 if f.get_value("video","raise_pad",0)==68 else 0
	adaptive = f.get_value("video","adaptive",false) == true
	for k: String in ["sensitivity","touch_scale","opacity"]:
		var v: Variant = f.get_value("video",k,1.0)
		if v is float and is_finite(v):
			set(k,clampf(v,0.5,1.0 if k == "opacity" else 1.5))
