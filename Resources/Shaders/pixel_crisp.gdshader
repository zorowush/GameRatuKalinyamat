shader_type canvas_item;
render_mode unshaded;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

void fragment() {
	vec2 tex_size = vec2(textureSize(TEXTURE, 0));
	vec2 inv_size = 1.0 / tex_size;
	vec2 p = UV * tex_size;
	vec2 fw = clamp(fwidth(p), vec2(1e-4), vec2(1.0));
	vec2 tx = p - 0.5;
	vec2 offset = clamp((fract(tx) - 0.5) / fw + 0.5, 0.0, 1.0);
	vec2 crisp_uv = (floor(tx) + 0.5 + offset) * inv_size;
	crisp_uv = clamp(crisp_uv, inv_size * 0.5, vec2(1.0) - inv_size * 0.5);
	vec4 tex_col = textureGrad(TEXTURE, crisp_uv, dFdx(UV), dFdy(UV));
	COLOR = tex_col * v_modulate;
}
