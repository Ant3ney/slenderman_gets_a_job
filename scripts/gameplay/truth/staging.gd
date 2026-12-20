extends "res://scripts/gameplay/courtroom/staging.gd"

const Lines := preload("res://scripts/gameplay/truth/dialogue.gd")
const Timeline := preload("res://scripts/gameplay/truth/timeline.gd")
const End := preload("res://scripts/gameplay/courtroom/courtroom_vocal_map.gd")
var cast := preload("res://scripts/gameplay/truth/cast.gd").new()
var vortex := preload("res://scripts/gameplay/truth/vortex.gd").new()
var lens := preload("res://scripts/gameplay/truth/camera.gd").new()
var return_home := preload("res://scripts/gameplay/truth/home.gd").new()
var memory := preload("res://scripts/gameplay/truth/memory.gd").new()
var _door_spill := OmniLight3D.new()
var cue: Dictionary


func build() -> void:
	court.chamber.free()
	court.chamber = preload("res://scripts/gameplay/truth/folding_chamber.gd").new()
	super()
	if OS.has_feature("web"):
		# The court and memories overlap. Keep both 3D buffers below the HUD resolution.
		for stage: Node3D in [court, opening]:
			var view := stage.get_viewport() as SubViewport
			view.size = Vector2i(960, 540)
	timeline.song(End.DURATION)
	court.play(timeline.cue)
	lens.court = court
	court.add_child(_door_spill)
	_door_spill.position = Vector3(0, 1.96, 13.69)
	_door_spill.omni_range = 7.2
	_door_spill.light_color = Color("#ffe8b4")
	cast.build(court)
	court.add_child(vortex)
	vortex.build(court)
	opening.add_child(memory)
	memory.build()
	return_home.build(opening)


func dialogue(out: bool, i: int, elapsed: float) -> void:
	cue = Timeline.speech(out, i, elapsed)
	_past.visible = out and i >= Lines.STREET
	_present.visible = not _past.visible
	memory.hide()
	if _past.visible:
		return_home.play(cue)
	else:
		_frame(false)


func perform(seconds: float) -> int:
	cue = Timeline.song(seconds)
	lens.frame(cue)
	var recall := lens.shot == "memory"
	_present.visible = lens.shot != "alibi"
	_past.visible = recall or not _present.visible
	memory.visible = recall
	if recall:
		opening.shop.hide()
		opening.street.hide()
		opening.neighbors.hide()
		memory.play(cue, lens.progress)
	elif not _present.visible:
		opening.memory("B.03A", lens.progress, seconds, true)
	_frame(recall)
	return -1 if cue.role.is_empty() else cue.line


func _frame(recall: bool) -> void:
	var c := cue
	if c.act != "song":
		lens.frame(c)
	court.chamber.hall.visible = not recall
	court.gallery.visible = not recall
	court.witnesses.visible = not recall
	court.judge.visible = not recall
	court.freddy.visible = not recall
	vortex.visible = _present.visible
	cast.play(c)
	var glow := 0.0
	if c.act == "pre":
		glow = 1.0 - smoothstep(Lines.WALK_END - 2.80, Lines.WALK_END + 0.40, c.time)
	elif c.act == "out":
		glow = smoothstep(19.0, 19.71, c.line + c.phase)
	for i in 2:
		var door := court.chamber.doors[i]
		door.visible = not recall
		door.rotation.y = (2 * i - 1) * glow * 1.47
	court.chamber.dawn.visible = glow > 0
	# The glowing surface belongs behind the witness's path through the hall.
	court.chamber.dawn.position.z = 3.1 if c.act == "pre" else 0.0
	_door_spill.visible = glow > 0 and not recall
	_door_spill.light_energy = glow * 1.25
	_light(c, glow, recall)
	vortex.play(c, cast.torso(), recall)


func _light(c: Dictionary, glow: float, recall: bool) -> void:
	var storm: float = c.fold
	var warm := 0.0
	if c.act == "song":
		var q: float = c.line + c.phase
		warm = smoothstep(3.7, 4.32, q) - smoothstep(6.75, 7.62, q)
	var dark := Color("#ed7851").lerp(Color("#ffcb96"), 1 - glow)
	var rim := Color("#ff9246").lerp(Color("#ffda99"), 1 - glow)
	var focus := court.camera.position - court.camera.basis.z * court._focus
	var start := smoothstep(0, 2.7, c.time) if c.act == "pre" else 1.0
	court._key.position = Vector3(-1.05, 2.94, 6.07).lerp(
		focus + court.camera.basis * Vector3(-1.51, 1.96, 1.66), start)
	court._key.light_color = Color("#ffc98a").lerp(Color("#ffe2b5"), start)
	court._key.light_energy = 1.31 - 0.36 * start + 0.19 * storm
	if lens.shot in ["hero", "final", "wave", "witness"]:
		court._key.light_energy += 0.64 * storm
	elif lens.shot in ["rows", "eli", "slender"]:
		court._key.light_energy *= 0.62
	court._sun.light_color = dark.lerp(Color("#a2aeef"), storm)
	court._sun.light_energy = 0.466 + 0.37 * (1 - glow) - 0.29 * storm
	var blast: float = c.pulse * (0.17 if c.effects else 0.76)
	court._rim.light_color = rim.lerp(Color("#a9d6ff") if c.second < 0.5 else Color("#ffc17b"),
		clampf(maxf(storm, blast), 0.0, 1.0))
	court._rim.light_energy = 0.819 + 0.35 * warm + storm * 0.97 + blast
	court.camera.environment.ambient_light_energy = 0.196 + 0.15 * (1 - glow) - 0.07 * storm
	court._paneling.set_shader_parameter(&"principal", court.freddy.position.lerp(focus, start))
	court._paneling.set_shader_parameter(&"evening", maxf(glow, storm))
	court._paneling.set_shader_parameter(&"sunlight", 0.18 + 0.62 * (1 - glow))
	court._glass.visible = not recall and (glow > 0 or not c.effects)
	if not court._glass.visible:
		return
	var uv := Vector2(-1, -1)
	if glow > 0 and lens.shot in ["point", "doors", "threshold", "approach", "exit"]:
		uv = court.camera.unproject_position(Vector3(0.42, 2.09, 14)) / court.get_viewport().get_visible_rect().size
	court._light.set_shader_parameter(&"focus", court._focus)
	court._light.set_shader_parameter(&"iris", 0.0 if c.effects else court._iris)
	court._light.set_shader_parameter(&"sun", 0.52 * (1 - glow) * (1 - storm))
	court._light.set_shader_parameter(&"source", uv)
	var flare := 1.34 + start * 1.04
	if lens.shot in ["threshold", "approach"]:
		flare *= 1.0 - 0.62 * smoothstep(Lines.WALK_START + 0.45, Lines.WALK_START + 1.48, c.time)
	court._light.set_shader_parameter(&"glow", glow * (0.21 if c.effects else flare))
