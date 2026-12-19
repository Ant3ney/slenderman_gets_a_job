extends Control

const Dialogue := preload("res://scripts/gameplay/courtroom/dialogue.gd")

var timeline := preload("res://scripts/gameplay/courtroom/timeline.gd").new()
var court := preload("res://scripts/gameplay/courtroom/court.gd").new()
var opening := preload("res://scripts/gameplay/courtroom/opening.gd").new()
var _past: TextureRect
var _present: TextureRect


func build() -> void:
	BakeryUI.tint(self, Color("#36271f"))
	_past = _layer(opening, false)
	_present = _layer(court, true)
	opening.build()
	court.build()
	court.camera.current = true


func _layer(stage: Node3D, transparent: bool) -> TextureRect:
	# Each set keeps its own world lights. Hidden layers stop rendering between cutaways.
	var view := SubViewport.new()
	view.size = Vector2i(BakeryUI.WIDTH, BakeryUI.HEIGHT)
	view.own_world_3d = true
	view.transparent_bg = transparent
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	view.add_child(stage)
	var layer := BakeryUI.art(self, view.get_texture())
	# Visibility-based viewport culling lags a cut by one frame on the Compatibility renderer.
	layer.visibility_changed.connect(func() -> void:
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if layer.visible else SubViewport.UPDATE_DISABLED
	)
	return layer


func speech(index: int, elapsed: float) -> void:
	_past.visible = index < Dialogue.COURT
	_present.visible = not _past.visible
	if _past.visible:
		opening.speech(index, elapsed)
	else:
		timeline.speech(index, elapsed)
		court.play(timeline.cue)


func perform(seconds: float) -> int:
	var line := timeline.song(seconds)
	var c := timeline.cue
	_past.visible = c.memory
	_present.visible = not c.cutaway
	if c.memory:
		opening.memory(c.id, c.phase, c.time, c.cutaway)
	if not c.cutaway:
		court.play(c)
	return line
