extends Node2D
## Demo de SSAS-2D: rectangulo con AA analitico (tecla A cambia el perfil),
## tres marcos neon con cada perfil, y pase SSAS a pantalla completa (Espacio).

var _font: Font
var _aa_rect: ColorRect
var _aa_prof: int = 1
var _ssas_rect: ColorRect
var _ssas_on: bool = false

const PROF_NAMES: Array = ["CRISP", "BALANCED", "SMOOTH_ART", "PERFORMANCE"]
const NEON_NAMES: Array = ["LASER_CRISP", "ARCADE_GLOW", "CYBER_HAZE"]


func _update_view_scale() -> void:
    var win_size: Vector2 = get_viewport().get_visible_rect().size
    if win_size.x <= 0.0 or win_size.y <= 0.0:
        return
    var s: float = minf(win_size.x / 1280.0, win_size.y / 720.0)
    var offset: Vector2 = Vector2((win_size.x - 1280.0 * s) * 0.5, (win_size.y - 720.0 * s) * 0.5)
    transform = Transform2D(Vector2(s, 0.0), Vector2(0.0, s), offset)


func _ready() -> void:
    get_tree().root.size_changed.connect(_update_view_scale)
    _update_view_scale()
    call_deferred("_update_view_scale")
    var lbl := Label.new()
    add_child(lbl)
    _font = lbl.get_theme_default_font()
    lbl.queue_free()

    # Ejemplo de suavizado analitico SDF (procedural_aa)
    _aa_rect = ColorRect.new()
    _aa_rect.position = Vector2(90, 150)
    _aa_rect.size = Vector2(460, 300)
    _aa_rect.material = ProceduralGfxAPI.create_material(ProceduralGfxAPI.SHADER_SDF_AA_PATH)
    ProceduralGfxAPI.apply_profile_to_material(_aa_rect.material, ProceduralGfxAPI.Profile.BALANCED)
    add_child(_aa_rect)

    # Tres marcos neon, un perfil por fila
    var profiles: Array = [ProceduralGfxAPI.NeonProfile.LASER_CRISP, ProceduralGfxAPI.NeonProfile.ARCADE_GLOW, ProceduralGfxAPI.NeonProfile.CYBER_HAZE]
    var cols: Array = [Color.html("#00cfff"), Color.html("#ff2fa8"), Color.html("#ffb000")]
    for i in range(3):
        var r := ColorRect.new()
        var sz := Vector2(560, 110)
        r.position = Vector2(620, 150 + float(i) * 130)
        r.size = sz
        r.material = ProceduralGfxAPI.create_neon_material(profiles[i], sz)
        ProceduralGfxAPI.set_neon_colors(r.material, cols[i], Color(1, 1, 1))
        r.material.set_shader_parameter("margin_px", 16.0)
        r.material.set_shader_parameter("corner_radius_px", 14.0)
        add_child(r)

    # Pase SSAS a pantalla completa (sobre una CanvasLayer; empieza oculto)
    var layer := CanvasLayer.new()
    layer.layer = 10
    add_child(layer)
    _ssas_rect = ColorRect.new()
    _ssas_rect.size = Vector2(1280, 720)
    _ssas_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    _ssas_rect.material = ProceduralGfxAPI.create_material(ProceduralGfxAPI.SHADER_SSAS_2D_PATH)
    ProceduralGfxAPI.apply_profile_to_material(_ssas_rect.material, ProceduralGfxAPI.Profile.BALANCED)
    _ssas_rect.visible = false
    layer.add_child(_ssas_rect)


func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey:
        var k: InputEventKey = event
        if not k.pressed or k.echo:
            return
        if k.keycode == KEY_A:
            _aa_prof = posmod(_aa_prof + 1, 4)
            var profs: Array = [ProceduralGfxAPI.Profile.CRISP, ProceduralGfxAPI.Profile.BALANCED, ProceduralGfxAPI.Profile.SMOOTH_ART, ProceduralGfxAPI.Profile.PERFORMANCE]
            ProceduralGfxAPI.apply_profile_to_material(_aa_rect.material, profs[_aa_prof])
            queue_redraw()
        elif k.keycode == KEY_SPACE:
            _ssas_on = not _ssas_on
            _ssas_rect.visible = _ssas_on
            queue_redraw()


func _text(txt: String, x: float, y: float, size: int, col: Color) -> void:
    draw_string(_font, Vector2(x, y), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), Color.html("#0a0e24"))
    _text("SSAS-2D — Demo de ProceduralGfxAPI", 90, 80, 36, Color(1, 1, 1))
    _text("AA analitico SDF · " + String(PROF_NAMES[_aa_prof]) + " [A]", 90, 478, 20, Color.html("#9fb0dd"))
    for i in range(3):
        _text("Neon " + String(NEON_NAMES[i]), 620, 150 + float(i) * 130 - 10, 18, Color.html("#9fb0dd"))
    _text("Pase SSAS a pantalla completa: " + ("ACTIVO (Espacio para quitar)" if _ssas_on else "inactivo (Espacio para activar)"), 90, 560, 22, Color.html("#37e06f") if _ssas_on else Color.html("#9fb0dd"))
    _text("Consejo: en movil/TV debil usa CRISP + LASER_CRISP y evita el pase SSAS.", 90, 596, 18, Color.html("#7d8bb0"))
    _text("Kike Fuentes Alvarez · SSAS-2D v1.0.0 · Licencia MIT", 90, 680, 16, Color.html("#5b6a94"))
