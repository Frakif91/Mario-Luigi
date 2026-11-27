@tool
class_name AnimatedSprite3DPro
extends AnimatedSprite3D

## Drop-in replacement for AnimatedSprite3D.
##
## Attach this script directly to your existing AnimatedSprite3D node
## (Node > Attach Script, point it at this file). This class *is* an
## AnimatedSprite3D - it just extends it - so every property, method and
## signal you already use keeps working exactly as before:
## sprite_frames, animation, frame, play(), play_backwards(), stop(),
## speed_scale, autoplay, centered, offset, pixel_size, flip_h/v,
## billboard, alpha_cut, alpha_scissor_threshold, modulate, the
## animation_finished/animation_changed/sprite_frames_changed signals...
## none of that changes. Your existing code that talks to the node does
## not need to change at all.
##
## What this fixes vs. the built-in node:
##  1. Sprites can rotate on the camera-facing (Z) axis while billboarded.
##     (Billboard mode normally eats rotation_degrees entirely - this is a
##     long-standing, still-open engine limitation.)
##  2. Color goes beyond a flat "modulate" multiply: tint, hue shift,
##     saturation and emission are all exposed as real properties.
##  3. Custom shading no longer breaks the SpriteFrames animation - this
##     class drives the current frame's texture into the shader itself
##     every frame, so animation and custom shading coexist.
##
## Limitations (by design, to keep this simple and robust):
##  - ALPHA_CUT_OPAQUE_PREPASS and alpha-hash modes aren't replicated;
##    ALPHA_CUT_DISCARD (the common case) is.
##  - Lighting is off by default (matches AnimatedSprite3D's default
##    shaded = false). If you want the sprite to react to scene lights,
##    remove "unshaded" from the render_mode line below.

@export_range(0.0, 360.0, 0.1) var spin_degrees: float = 0.0
@export var auto_spin_speed: float = 0.0 # degrees/sec, optional constant spin on top of spin_degrees
@export var tint_color: Color = Color(1, 1, 1, 1)
@export_range(-1.0, 1.0, 0.01) var hue_shift: float = 0.0
@export_range(0.0, 3.0, 0.01) var saturation: float = 1.0
@export_range(0.0, 5.0, 0.01) var emission_strength: float = 0.0
@export_tool_button("Reset Rotation") var f_reset = (func(): _spin_accum = 0.0)

@export_group("Rainbow")
@export var r_enabled : bool = false
@export var r_sat := 0.5
@export var r_speed := 0.7
@export var _r_color : Color = Color.WHITE
@export_range(0.0, 10.0, 0.05) var r_illumination := 5.0

var _mat: ShaderMaterial
var _cull_disabled_cache: bool
var _last_animation: StringName = &""
var _last_frame: int = -1
var _last_modulate: Color = Color(1, 1, 1, 1)
var _last_billboard_mode: int = -1
var _spin_accum: float = 0.0

var _r_hue_delta := 0.0


func _init() -> void:
	_mat = ShaderMaterial.new()
	_cull_disabled_cache = double_sided
	_mat.shader = _make_shader(_cull_disabled_cache)
	material_override = _mat


func _ready() -> void:
	_sync_texture(true)
	_sync_uniforms(true)


func _process(delta: float) -> void:
	if auto_spin_speed != 0.0:
		_spin_accum = fmod(_spin_accum + auto_spin_speed * delta, 360.0)

	if double_sided != _cull_disabled_cache:
		_cull_disabled_cache = double_sided
		_mat.shader = _make_shader(_cull_disabled_cache)
	
	if r_enabled:
		saturation = r_sat
		_r_hue_delta += delta * r_speed
		_r_color = Color.from_hsv(wrapf(_r_hue_delta,0.0,1.0),r_sat, 1.0)
		tint_color = Color(_r_color.r * r_illumination, _r_color.g * r_illumination, _r_color.b * r_illumination)

	_sync_texture(false)
	_sync_uniforms(false)


func _sync_texture(force: bool) -> void:
	if sprite_frames == null:
		return
	if force or animation != _last_animation or frame != _last_frame:
		_last_animation = animation
		_last_frame = frame
		if sprite_frames.has_animation(animation):
			var tex := sprite_frames.get_frame_texture(animation, frame)
			if tex:
				_mat.set_shader_parameter("albedo_texture", tex)


func _sync_uniforms(force: bool) -> void:
	if force or modulate != _last_modulate:
		_last_modulate = modulate
		_mat.set_shader_parameter("modulate_color", modulate)
	if force or billboard != _last_billboard_mode:
		_last_billboard_mode = billboard
		_mat.set_shader_parameter("billboard_mode", billboard)

	_mat.set_shader_parameter("rotation_deg", spin_degrees + _spin_accum)
	_mat.set_shader_parameter("tint_color", tint_color)
	_mat.set_shader_parameter("hue_shift", hue_shift)
	_mat.set_shader_parameter("saturation", saturation)
	_mat.set_shader_parameter("emission_strength", emission_strength)
	_mat.set_shader_parameter("alpha_scissor", alpha_scissor_threshold)
	_mat.set_shader_parameter("use_alpha_cut", alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD)


func _make_shader(cull_disabled: bool) -> Shader:
	var sh := Shader.new()
	var cull := "cull_disabled" if cull_disabled else "cull_back"
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, %s, unshaded;

uniform sampler2D albedo_texture : source_color, filter_nearest;
uniform vec4 modulate_color : source_color = vec4(1.0);
uniform vec4 tint_color : source_color = vec4(1.0);
uniform float rotation_deg = 0.0;
uniform float hue_shift : hint_range(-1.0, 1.0) = 0.0;
uniform float saturation : hint_range(0.0, 3.0) = 1.0;
uniform float emission_strength : hint_range(0.0, 5.0) = 0.0;
uniform float alpha_scissor = 0.5;
uniform bool use_alpha_cut = false;
uniform int billboard_mode = 0; // 0 = disabled, 1 = full billboard, 2 = Y-locked billboard

vec3 shift_hue(vec3 color, float shift) {
	vec3 k = vec3(0.57735);
	float cos_a = cos(shift * 6.2831853);
	float sin_a = sin(shift * 6.2831853);
	return color * cos_a + cross(k, color) * sin_a + k * dot(k, color) * (1.0 - cos_a);
}

void vertex() {
	mat4 mv = MODELVIEW_MATRIX;

	if (billboard_mode == 1) {
		// Full billboard: discard the model's own rotation entirely,
		// always face the camera on every axis.
		mv = VIEW_MATRIX * mat4(
			INV_VIEW_MATRIX[0],
			INV_VIEW_MATRIX[1],
			INV_VIEW_MATRIX[2],
			MODEL_MATRIX[3]
		);
	} else if (billboard_mode == 2) {
		// Y-locked billboard: keep feet planted, only yaw toward the camera.
		vec3 up = vec3(0.0, 1.0, 0.0);
		vec3 right = normalize(cross(up, INV_VIEW_MATRIX[2].xyz));
		vec3 fwd = normalize(cross(right, up));
		mv = VIEW_MATRIX * mat4(
			vec4(right, 0.0),
			vec4(up, 0.0),
			vec4(fwd, 0.0),
			MODEL_MATRIX[3]
		);
	}

	// Rotate the quad itself BEFORE the billboard facing is applied.
	// This is the piece the built-in node can't do: because it's baked
	// into VERTEX rather than the facing matrix, it survives billboarding.
	float rad = radians(rotation_deg);
	float c = cos(rad);
	float s = sin(rad);
	VERTEX.xy = mat2(vec2(c, -s), vec2(s, c)) * VERTEX.xy;

	MODELVIEW_MATRIX = mv;
	MODELVIEW_NORMAL_MATRIX = mat3(mv);
}

void fragment() {
	vec4 tex_color = texture(albedo_texture, UV);
	vec3 rgb = tex_color.rgb;

	rgb = shift_hue(rgb, hue_shift);
	float gray = dot(rgb, vec3(0.299, 0.587, 0.114));
	rgb = mix(vec3(gray), rgb, saturation);
	rgb *= tint_color.rgb * modulate_color.rgb;

	ALBEDO = rgb;
	ALPHA = tex_color.a * tint_color.a * modulate_color.a;
	EMISSION = rgb * emission_strength;

	if (use_alpha_cut && ALPHA < alpha_scissor) {
		discard;
	}
}
""" % cull
	return sh