extends ColorRect

const GLASS := preload("res://scripts/gameplay/passage/glass.gdshader")
const AMBER := Color("#ffd28b")
const ICE := Color("#8cdaff")
var _glass := ShaderMaterial.new()
var _finder := Control.new()
var _dot := Control.new()


static func aim(camera: Camera3D, eye: Vector3, target: Vector3, angle := 40.0, roll := 0.0) -> void:
	# Reusing even a rounded scale from the last roll can move edges in still shots.
	var facing := Basis.looking_at(target - eye) * Basis(Vector3.BACK, roll)
	camera.transform = Transform3D(facing, eye)
	camera.fov = angle


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	size = BakeryUI.STAGE.size
	_glass.shader = GLASS
	material = _glass
	_finder.mouse_filter = MOUSE_FILTER_IGNORE
	BakeryUI.place(self, _finder, BakeryUI.STAGE)
	var label := BakeryUI.label(_finder, "REC", Rect2(78, 172, 76, 32), 22)
	label.add_theme_constant_override(&"outline_size", 5)
	label.add_theme_color_override(&"font_outline_color", Color("#091115"))
	_dot.mouse_filter = MOUSE_FILTER_IGNORE
	_finder.add_child(_dot)
	_dot.draw.connect(func() -> void: _dot.draw_circle(Vector2(61, 189), 7.0, Color("#ff533a")))
	_finder.draw.connect(_frame)
	hide()


func _frame() -> void:
	for x in [32, 1248]:
		for y in [161, 682]:
			var corner := Vector2(x, y)
			var dx := Vector2.RIGHT * (27 if x < 640 else -27)
			var dy := Vector2.DOWN * (27 if y < 360 else -27)
			_finder.draw_polyline([corner + dx, corner, corner + dy], Color(1, 1, 1, 0.69), 2.0)


# The viewfinder and glass sit below all the controls and the note highway.
func expose(camera: Camera3D, t: float, power: float, at: Vector3, flare: float,
		ice := false, recording := false) -> void:
	visible = power > 0.001 or recording
	if not visible:
		return
	_finder.visible = recording
	if recording:
		_dot.modulate.a = 0.85 + 0.15 * cos(t * 5.0)
	var uv := Vector2.ZERO
	if flare > 0.0 and not camera.is_position_behind(at):
		uv = camera.unproject_position(at) / size
		var edge := (uv - Vector2.ONE * 0.5).abs()
		flare *= 1.0 - smoothstep(0.42, 0.52, maxf(edge.x, edge.y))
	else:
		flare = 0
	_glass.set_shader_parameter(&"lamp", uv)
	_glass.set_shader_parameter(&"intensity", power)
	_glass.set_shader_parameter(&"recording", 1.0 if recording else 0.0)
	_glass.set_shader_parameter(&"glint", flare)
	_glass.set_shader_parameter(&"tint", Vector3(ICE.r, ICE.g, ICE.b) if ice else Vector3(AMBER.r, AMBER.g, AMBER.b))
