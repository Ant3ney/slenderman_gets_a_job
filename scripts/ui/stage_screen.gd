class_name StageScreen
extends Control

signal requested(destination: StringName)

@export var backdrop: Texture2D

var primary: Control


func focus_primary() -> void:
	if is_instance_valid(primary):
		primary.grab_focus()


func handle_back() -> bool:
	return false


func action(
	copy: String, bounds: Rect2, destination: StringName, variation: StringName = &"Button"
) -> Button:
	var control := BakeryUI.button(copy, variation)
	BakeryUI.place(self, control, bounds)
	control.pressed.connect(func() -> void: requested.emit(destination))
	return control


func draw_backdrop() -> void:
	BakeryUI.tint(self, BakeryUI.NIGHT)
	if backdrop:
		BakeryUI.art(self, backdrop)
