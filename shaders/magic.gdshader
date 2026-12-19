shader_type spatial;
render_mode unshaded;

uniform float freq;
uniform float bloom = 1.0;

varying vec3 worldPos;

void vertex() {
	worldPos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 pos = worldPos.xz * freq;
	
	float v = 0.0;
	v += sin(pos.x * 6.0 + TIME);
	v += sin(pos.y * 5.0 + TIME * 1.3);
	v += sin((pos.x + pos.y) * 5.0 + TIME * 0.7);
	
	vec2 centre = vec2(sin(TIME * 0.4), cos(TIME * 0.5)) * 0.5;
	v += sin(length(pos + centre) * 12.0 + TIME);
	v *= 0.25;
	
	ALBEDO = vec3(
		0.5 + 0.5 * sin(PI * v),
		0.5 + 0.5 * sin(PI * v + (PI / 3.0)),
		0.5 + 0.5 * sin(PI * v + (PI * 1.3))
	);
	ALBEDO *= bloom;
}
