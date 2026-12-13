class_name ProceduralGfxAPI
extends RefCounted

const ADDON_VERSION := "1.0.0"

static var _uniform_cache: Dictionary = {}

const SHADER_SDF_AA_PATH := "res://addons/procedural_gfx/shaders/procedural_aa.gdshader"
const SHADER_NEON_SDF_PATH := "res://addons/procedural_gfx/shaders/neon_sdf_aspect.gdshader"
const SHADER_SSAS_2D_PATH := "res://addons/procedural_gfx/shaders/ssas_2d.gdshader"

enum Profile {
	CRISP,
	BALANCED,
	SMOOTH_ART,
	PERFORMANCE
}

enum NeonProfile {
	LASER_CRISP,
	ARCADE_GLOW,
	CYBER_HAZE
}

const PROFILES := {
	Profile.CRISP: {
		"aa_softness": 0.75,
		"softness": 0.25,
		"sharpen": 0.35,
		"msaa_2d": Viewport.MSAA_2X
	},
	Profile.BALANCED: {
		"aa_softness": 1.0,
		"softness": 0.55,
		"sharpen": 0.25,
		"msaa_2d": Viewport.MSAA_4X
	},
	Profile.SMOOTH_ART: {
		"aa_softness": 1.45,
		"softness": 0.85,
		"sharpen": 0.10,
		"msaa_2d": Viewport.MSAA_4X
	},
	Profile.PERFORMANCE: {
		"aa_softness": 0.65,
		"softness": 0.0,
		"sharpen": 0.0,
		"msaa_2d": Viewport.MSAA_DISABLED
	}
}

const NEON_PROFILES := {
	NeonProfile.LASER_CRISP: {
		"line_thickness_px": 2.5,
		"glow_size_px": 18.0,
		"glow_intensity": 1.05,
		"aa_px": 0.9
	},
	NeonProfile.ARCADE_GLOW: {
		"line_thickness_px": 3.0,
		"glow_size_px": 28.0,
		"glow_intensity": 1.35,
		"aa_px": 1.15
	},
	NeonProfile.CYBER_HAZE: {
		"line_thickness_px": 3.5,
		"glow_size_px": 45.0,
		"glow_intensity": 1.7,
		"aa_px": 1.4
	}
}

static func get_version() -> String:
	return ADDON_VERSION

static func load_shader(path: String) -> Shader:
	if not ResourceLoader.exists(path):
		return null
	return ResourceLoader.load(path) as Shader

static func create_material(shader_path: String) -> ShaderMaterial:
	var shader := load_shader(shader_path)
	if shader == null:
		return null
	var mat := ShaderMaterial.new()
	mat.shader = shader
	return mat

static func create_neon_material(profile: NeonProfile = NeonProfile.ARCADE_GLOW, size_px: Vector2 = Vector2(256.0, 256.0)) -> ShaderMaterial:
	var mat := create_material(SHADER_NEON_SDF_PATH)
	if mat == null:
		return null
	set_size_px(mat, size_px)
	apply_neon_profile(mat, profile)
	return mat

static func set_size_px(mat: ShaderMaterial, size_px: Vector2) -> void:
	if mat and _has_uniform(mat, "size_px"):
		mat.set_shader_parameter("size_px", size_px)

static func set_neon_colors(mat: ShaderMaterial, neon_color: Color, core_color: Color) -> void:
	if mat == null:
		return
	if _has_uniform(mat, "neon_color"):
		mat.set_shader_parameter("neon_color", neon_color)
	if _has_uniform(mat, "core_color"):
		mat.set_shader_parameter("core_color", core_color)

static func apply_profile_to_material(mat: ShaderMaterial, profile: Profile) -> void:
	if mat == null or mat.shader == null:
		return
	var cfg: Dictionary = PROFILES.get(profile, PROFILES[Profile.BALANCED])
	for key in cfg.keys():
		if _has_uniform(mat, key):
			mat.set_shader_parameter(key, cfg[key])

static func apply_neon_profile(mat: ShaderMaterial, profile: NeonProfile) -> void:
	if mat == null or mat.shader == null:
		return
	var cfg: Dictionary = NEON_PROFILES.get(profile, NEON_PROFILES[NeonProfile.ARCADE_GLOW])
	for key in cfg.keys():
		if _has_uniform(mat, key):
			mat.set_shader_parameter(key, cfg[key])

static func apply_profile_to_viewport(viewport: Viewport, profile: Profile) -> void:
	if viewport == null:
		return
	var cfg: Dictionary = PROFILES.get(profile, PROFILES[Profile.BALANCED])
	viewport.msaa_2d = cfg["msaa_2d"]

static func _has_uniform(mat: ShaderMaterial, uniform_name: String) -> bool:
	var shader := mat.shader
	if shader == null:
		return false
	var names: Array = _uniform_cache.get(shader, [])
	if names.is_empty() and not _uniform_cache.has(shader):
		for param in shader.get_shader_uniform_list():
			names.append(String(param.get("name", "")))
		_uniform_cache[shader] = names
	return names.has(uniform_name)
