shader_type canvas_item;
render_mode blend_add;

uniform vec4 outer_color : source_color = vec4(0.18, 0.65, 1.0, 1.0);
uniform vec4 core_color : source_color = vec4(0.95, 0.99, 1.0, 1.0);

uniform int bolt_count : hint_range(1, 10) = 6;
uniform float max_radius : hint_range(0.1, 0.48) = 0.44;
uniform float bolt_thickness : hint_range(0.001, 0.015) = 0.004;
uniform float jitter_amount : hint_range(0.02, 0.25) = 0.11;
uniform float detail_scale : hint_range(2.0, 16.0) = 6.5;
uniform float crackle_speed : hint_range(0.5, 15.0) = 4.5;
uniform float burst_speed : hint_range(0.5, 10.0) = 2.6;
uniform float core_size : hint_range(0.01, 0.15) = 0.045;
uniform float brightness : hint_range(0.5, 4.0) = 1.8;

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Bruit 2D lisse (sans marches d'escalier)
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);

	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));

	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// 4 octaves de FBM pour des cassures électriques organiques
float fbm(vec2 p) {
	float value = 0.0;
	float amp = 0.5;
	mat2 rot = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	for (int i = 0; i < 4; i++) {
		value += amp * vnoise(p);
		p = rot * p * 2.05;
		amp *= 0.5;
	}
	return value;
}

void fragment() {
	vec2 p = UV - vec2(0.5);
	float r = length(p);

	// Fondu circulaire sur les bords pour ne jamais voir le carré du ColorRect
	float edge_fade = 1.0 - smoothstep(0.36, 0.5, r);
	if (edge_fade <= 0.001) {
		COLOR = vec4(0.0);
	} else {
		float total_energy = 0.0;

		for (int i = 0; i < 10; i++) {
			if (i >= bolt_count) {
				break;
			}
			float fi = float(i);

			// Cycle indépendant par éclair (ne clignotent pas tous en même temps)
			float cycle = TIME * burst_speed * (0.75 + 0.5 * hash11(fi * 17.3)) + fi * 1.618;
			float id = floor(cycle);
			float life = fract(cycle);

			// Apparition sèche, extinction rapide avec crépitement
			float env = smoothstep(0.0, 0.06, life) * (1.0 - smoothstep(0.12, 0.72, life));
			env *= 0.65 + 0.35 * hash11(floor(TIME * 40.0) + fi * 23.1);
			if (env < 0.01) {
				continue;
			}

			float angle = hash11(id * 73.1 + fi * 31.7) * 6.2831853;
			float reach = max_radius * (0.45 + 0.55 * hash11(id * 19.3 + fi * 47.1));

			vec2 dir = vec2(cos(angle), sin(angle));
			vec2 perp = vec2(-dir.y, dir.x);

			float x = dot(p, dir);
			float y = dot(p, perp);

			// Masque doux le long du rayon
			float len_mask = smoothstep(-0.015, 0.025, x) * (1.0 - smoothstep(reach * 0.65, reach, x));
			if (len_mask < 0.001) {
				continue;
			}

			float t = clamp(x / reach, 0.0, 1.0);
			float anchor = smoothstep(0.0, 0.25, t);

			// Déformation organique de l'arc principal
			float n_main = (fbm(vec2(t * detail_scale, id * 13.7 + TIME * crackle_speed)) - 0.5) * 2.0;
			float offset_main = n_main * jitter_amount * anchor;
			float d_main = abs(y - offset_main);

			float thick = bolt_thickness * mix(1.0, 0.25, t);
			float main_arc = pow(thick / (d_main + thick * 0.6), 1.65);

			// Arc secondaire plus fin qui se sépare du tronc principal
			float n_sub = (fbm(vec2(t * detail_scale * 1.5, id * 29.1 - TIME * crackle_speed * 1.3)) - 0.5) * 2.0;
			float offset_sub = offset_main * 0.6 + n_sub * jitter_amount * 1.35 * anchor;
			float d_sub = abs(y - offset_sub);
			float sub_arc = pow((thick * 0.55) / (d_sub + thick * 0.5), 1.85) * 0.55;

			total_energy += (main_arc + sub_arc) * len_mask * env;
		}

		// Point chaud au centre du court-circuit
		float core_flicker = 0.75 + 0.25 * sin(TIME * 43.0) * cos(TIME * 29.0);
		float center_glow = pow(core_size / (r + core_size), 2.4) * core_flicker * 1.35;

		float energy = (total_energy + center_glow) * edge_fade * brightness;

		// Mélange HDR : halo bleu électrique -> cœur blanc brûlant
		vec3 col = outer_color.rgb * energy + core_color.rgb * smoothstep(0.75, 2.2, energy);
		float alpha = clamp(energy * outer_color.a, 0.0, 1.0);

		COLOR = vec4(col, alpha);
	}
}