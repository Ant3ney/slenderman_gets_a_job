class_name BakeryUI
extends RefCounted

const WIDTH := 1280
const HEIGHT := 720
const STAGE := Rect2(0, 0, WIDTH, HEIGHT)

const COAL := Color("#182630")
const IVORY := Color("#f3e7ce")
const BRASS := Color("#b69a60")
const AMBER := Color("#d69a51")
const NIGHT := Color("#0a1218")

const STANDARD_THEME := preload("res://resources/themes/bakery.tres")
const TITLE_FACE := preload("res://assets/fonts/CinzelDecorative-Bold.ttf")
const ITALIC_FACE := preload("res://assets/fonts/CormorantGaramond-Italic.ttf")

static var _contrast_theme: Theme


static func active_theme() -> Theme:
	if not GamePrefs.high_contrast:
		return STANDARD_THEME
	if _contrast_theme:
		return _contrast_theme

	_contrast_theme = STANDARD_THEME.duplicate(true) as Theme
	for kind in _contrast_theme.get_type_list():
		for property in _contrast_theme.get_color_list(kind):
			var tint := Color.WHITE
			if "disabled" in property:
				tint = Color("#b3bfc5")
			elif kind == &"Accent" or "focus" in property or "hover" in property:
				tint = Color("#ffe09a")
			_contrast_theme.set_color(property, kind, tint)
		for property in _contrast_theme.get_stylebox_list(kind):
			var box := _contrast_theme.get_stylebox(property, kind) as StyleBoxFlat
			if box == null:
				continue
			var color := Color("#071018")
			if property in [&"hover", &"pressed", &"focus"]:
				color = Color("#29374a")
			elif property in [&"fill", &"grabber_area", &"grabber_area_highlight"]:
				color = Color("#ffe09a")
			elif property == &"slider":
				color = Color("#a9b4b7")
			box.bg_color = color
			box.border_color = Color("#ffe09a")
			if property == &"focus":
				box.set_border_width_all(2)
	return _contrast_theme


static func place(parent: Control, control: Control, bounds: Rect2) -> void:
	parent.add_child(control)
	control.position = bounds.position
	control.size = bounds.size


static func label(
	parent: Control, copy: String, bounds: Rect2, point_size: int,
	variation: StringName = &"Label", centered := false
) -> Label:
	var control := Label.new()
	control.text = copy
	control.theme_type_variation = variation
	control.add_theme_font_size_override(&"font_size", point_size)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if centered:
		control.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	place(parent, control, bounds)
	return control


static func button(copy: String, variation: StringName = &"Button") -> Button:
	var control := Button.new()
	control.text = copy
	control.theme_type_variation = variation
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	control.pressed.connect(GamePrefs.play_click)
	return control


static func art(parent: Control, texture: Texture2D, bounds := STAGE) -> TextureRect:
	var control := TextureRect.new()
	control.texture = texture
	control.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	control.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(parent, control, bounds)
	return control


static func tint(parent: Control, color: Color, bounds := STAGE) -> ColorRect:
	var control := ColorRect.new()
	control.color = color
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(parent, control, bounds)
	return control


static func shade(parent: Control, bounds: Rect2, from: Color, to: Color, vertical := false) -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, from)
	gradient.set_color(1, to)
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 2 if vertical else 128
	texture.height = 128 if vertical else 2
	texture.fill_to = Vector2(0, 1) if vertical else Vector2(1, 0)
	var control := art(parent, texture, bounds)
	control.stretch_mode = TextureRect.STRETCH_SCALE


static func rule(parent: Control, center: Vector2, width: float) -> void:
	var ornament := Control.new()
	ornament.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(parent, ornament, Rect2(center - Vector2(width / 2.0, 0), Vector2(width, 1)))
	ornament.draw.connect(func() -> void:
		var middle := width / 2.0
		var line := Color(BRASS, 0.68)
		ornament.draw_line(Vector2.ZERO, Vector2(middle - 13, 0), line)
		ornament.draw_line(Vector2(middle + 13, 0), Vector2(width, 0), line)
		ornament.draw_colored_polygon(PackedVector2Array([
			Vector2(middle - 5, 0), Vector2(middle, -4),
			Vector2(middle + 5, 0), Vector2(middle, 4)
		]), BRASS)
	)


static func plaque(parent: Control, bounds: Rect2) -> Panel:
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place(parent, panel, bounds)
	return panel


static func link_vertical(entries: Array[Control]) -> void:
	for index in entries.size():
		var entry := entries[index]
		var above := entries[wrapi(index - 1, 0, entries.size())]
		var below := entries[wrapi(index + 1, 0, entries.size())]
		entry.focus_neighbor_top = entry.get_path_to(above)
		entry.focus_neighbor_bottom = entry.get_path_to(below)
		entry.focus_previous = entry.get_path_to(above)
		entry.focus_next = entry.get_path_to(below)
