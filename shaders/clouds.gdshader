shader_type spatial;

uniform int count;
uniform sampler2D[32] noise : filter_nearest_mipmap;
uniform sampler2D grad;
uniform vec2[32] speed;
uniform vec2[32] stretch;

// meat
uniform bool usePeter;
uniform sampler2D peterAlpha;

void fragment() {
	float value = 0.0;
	
	for (int i = 0; i < count; i++) {
		value += texture(noise[i], UV * stretch[i] + TIME * speed[i]).r;
	}
	
	value /= float(count);
	
	vec4 colour = texture(grad, vec2(value));
	ALBEDO = colour.rgb;
	ALPHA = colour.a;
	
	if ( usePeter ) { ALPHA = clamp(ALPHA - texture(peterAlpha, UV).r, 0.0, 1.0); }
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
