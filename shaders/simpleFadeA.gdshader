shader_type spatial;

uniform sampler2D tex : source_color, filter_nearest_mipmap;

void fragment() {
	float biggestDistance = max(distance(UV.x, 0.5), distance(UV.y, 0.5));
	vec4 colour = texture(tex, UV);
	ALBEDO = colour.rgb;
	ALPHA = colour.a - biggestDistance * 2.0;
}
