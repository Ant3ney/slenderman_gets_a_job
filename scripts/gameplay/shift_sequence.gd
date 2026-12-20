@abstract
class_name ShiftSequence
extends Control

signal opening_finished
signal coda_finished
signal pause_requested
signal rhythm_visibility_changed(visible: bool, seconds: float)

var entry: Button
var theater := false


@abstract func setup(game: RhythmGameController) -> void
@abstract func prepare_opening() -> void
@abstract func reveal_opening() -> void
@abstract func show_song() -> void
@abstract func sync(seconds: float) -> void
@abstract func reset() -> void
@abstract func set_paused(paused: bool) -> void
@abstract func stop() -> void


func warm_up() -> void:
	pass


func play_coda() -> void:
	coda_finished.emit()
