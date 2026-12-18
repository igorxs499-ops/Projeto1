class_name Trampling
extends RefCounted
## Shared red/green pressure field. Red holds the sole print, green holds ground and foliage compression.

const ORIGIN := Vector2(-36.0,-63.0)
const EXTENT := Vector2(72.0,104.0)
const RESOLUTION := Vector2i(1024,1280)
const STRIDE := .58
var field := Image.create_empty(RESOLUTION.x,RESOLUTION.y,false,Image.FORMAT_RG8)
var texture := ImageTexture.create_from_image(field)
var spacing := 0.0
var foot := -1
var marks := 0

func clear() -> void:
	if marks > 0:
		field.fill(Color(0,0,0))
		texture.update(field)
	marks = 0
	foot = -1
	spacing = 0.0

func update_walk(from: Vector3, to: Vector3, grounded: bool) -> void:
	var movement := Vector2(to.x-from.x,to.z-from.z)
	var travel := movement.length()
	if not grounded or travel > 0.6:
		spacing = 0.0
		return
	if travel < .005:
		return
	spacing += travel
	if spacing < STRIDE:
		return
	spacing = fmod(spacing,STRIDE)
	var heading := movement / travel
	var side := Vector2(-heading.y,heading.x)
	foot = -foot
	imprint(Vector2(to.x,to.z) + side * (.123*foot),heading)

func imprint(center: Vector2, heading: Vector2) -> void:
	var scale := Vector2(RESOLUTION) / EXTENT
	var midpoint := (center-ORIGIN)*scale
	if not Rect2(Vector2.ZERO,Vector2(RESOLUTION)).has_point(midpoint):
		return
	var origin := Vector2i(midpoint)
	var side := Vector2(-heading.y,heading.x)
	for py: int in range(maxi(origin.y-7,0),mini(origin.y+8,RESOLUTION.y)):
		for px: int in range(maxi(origin.x-8,0),mini(origin.x+9,RESOLUTION.x)):
			var offset := (Vector2(px+.5,py+.5)-midpoint) / scale
			var lateral := offset.dot(side)
			var length := offset.dot(heading)
			var heel := Vector2(lateral/.102,(length+.119)/.116).length()
			var toe := Vector2((lateral-.016)/.124,(length-.073)/.142).length()
			var ridge := smoothstep(.26,.58,absf(sin(38.0*length+2.7*sin(lateral*23.0))))
			var print_depth := (1.0-smoothstep(.53,1.17,minf(heel,toe))) * (.73+.27*ridge)
			var pressure := 1.0-smoothstep(.049,.44,Vector2(lateral*1.21,length*.80).length())
			if print_depth > .001 or pressure > .001:
				var old := field.get_pixel(px,py)
				field.set_pixel(px,py,Color(maxf(old.r,print_depth),minf(1.0,old.g+pressure*.72),0))
	texture.update(field)
	marks += 1

func configure(material: ShaderMaterial) -> void:
	material.set_shader_parameter("pressure_map",texture)
	material.set_shader_parameter("pressure_origin",ORIGIN)
	material.set_shader_parameter("pressure_extent",EXTENT)
