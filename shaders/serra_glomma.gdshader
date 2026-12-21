shader_type sky;
#include "res://shaders/serra_glomma.gdshaderinc"

uniform sampler2D panorama : source_color, filter_linear, repeat_enable;

void sky() {
	vec2 uv = glomma_panorama_uv(SKY_COORDS);
	COLOR = glomma_sky_color(texture(panorama, uv).rgb, EYEDIR.y);
}
