extends Node

signal prompts_changed

enum Layout { GENERIC, XBOX, PLAYSTATION, NINTENDO }

const LANE_BUTTONS: Array[JoyButton] = [
	JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_A, JOY_BUTTON_RIGHT_SHOULDER
]
const BUTTON_LABELS := {
	Layout.GENERIC: {
		JOY_BUTTON_LEFT_SHOULDER: "L Shoulder",
		JOY_BUTTON_A: "Bottom face",
		JOY_BUTTON_B: "Right face",
		JOY_BUTTON_RIGHT_SHOULDER: "R Shoulder",
	},
	Layout.XBOX: {
		JOY_BUTTON_LEFT_SHOULDER: "LB",
		JOY_BUTTON_A: "A",
		JOY_BUTTON_B: "B",
		JOY_BUTTON_RIGHT_SHOULDER: "RB",
	},
	Layout.PLAYSTATION: {
		JOY_BUTTON_LEFT_SHOULDER: "L1",
		JOY_BUTTON_A: "×",
		JOY_BUTTON_B: "○",
		JOY_BUTTON_RIGHT_SHOULDER: "R1",
	},
	Layout.NINTENDO: {
		JOY_BUTTON_LEFT_SHOULDER: "L",
		JOY_BUTTON_A: "B",
		JOY_BUTTON_B: "A",
		JOY_BUTTON_RIGHT_SHOULDER: "R",
	},
}

var _layouts: Dictionary[int, Layout] = {}
var _active_device := -1
var _using_controller := false


func _ready() -> void:
	if not InputMap.has_action(&"pause_game"):
		InputMap.add_action(&"pause_game")
	InputMap.action_add_event(&"pause_game", button_event(JOY_BUTTON_START))
	Input.joy_connection_changed.connect(_on_connection_changed)
	for device in Input.get_connected_joypads():
		_on_connection_changed(device, true)
	# Track presses before the rhythm judge or a focused control consumes them.
	get_window().window_input.connect(_on_window_input)


func using_controller() -> bool:
	return _using_controller


func lane_label(lane: int) -> String:
	var button := LANE_BUTTONS[lane]
	return "D-pad ↓" if button == JOY_BUTTON_DPAD_DOWN else BUTTON_LABELS[_active_layout()][button]


func confirm_label() -> String:
	var layout := _active_layout()
	return BUTTON_LABELS[layout][_confirm_button(layout)]


func back_label() -> String:
	var layout := _active_layout()
	return BUTTON_LABELS[layout][_back_button(layout)]


static func button_event(button: JoyButton, device := -1) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button
	return event



func _active_layout() -> Layout:
	return _layouts.get(_active_device, Layout.GENERIC)


static func _confirm_button(layout: Layout) -> JoyButton:
	return JOY_BUTTON_B if layout == Layout.NINTENDO else JOY_BUTTON_A


static func _back_button(layout: Layout) -> JoyButton:
	return JOY_BUTTON_A if layout == Layout.NINTENDO else JOY_BUTTON_B



func _on_window_input(event: InputEvent) -> void:
	var stick_moved: bool = event is InputEventJoypadMotion and (
		event.axis == JOY_AXIS_LEFT_X or event.axis == JOY_AXIS_LEFT_Y
	) and absf(event.axis_value) >= 0.55
	if stick_moved or (event is InputEventJoypadButton and event.is_pressed()):
		if not _layouts.has(event.device) and event.device in Input.get_connected_joypads():
			_on_connection_changed(event.device, true)
		if _layouts.has(event.device) and (not _using_controller or _active_device != event.device):
			_active_device = event.device
			_using_controller = true
			prompts_changed.emit()
	elif _using_controller and event.is_pressed() and not event.is_echo() and (
		event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch
	):
		_using_controller = false
		prompts_changed.emit()



func _on_connection_changed(device: int, connected: bool) -> void:
	if connected == _layouts.has(device):
		return
	if connected:
		var layout := _detect_device(device)
		_layouts[device] = layout
		InputMap.action_add_event(&"ui_accept", button_event(_confirm_button(layout), device))
		InputMap.action_add_event(&"ui_cancel", button_event(_back_button(layout), device))
		if _active_device == -1:
			_active_device = device
			_using_controller = true
			prompts_changed.emit()
	else:
		var layout := _layouts[device]
		InputMap.action_erase_event(&"ui_accept", button_event(_confirm_button(layout), device))
		InputMap.action_erase_event(&"ui_cancel", button_event(_back_button(layout), device))
		_layouts.erase(device)
		if _active_device == device:
			_active_device = -1 if _layouts.is_empty() else _layouts.keys()[0]
			_using_controller = _using_controller and _active_device != -1
			prompts_changed.emit()


func _detect_device(device: int) -> Layout:
	var name := Input.get_joy_name(device)
	var info := Input.get_joy_info(device)
	var vendor := int(info.get("vendor_id", 0))
	var raw_name := str(info.get("raw_name", ""))
	if OS.has_feature("web"):
		# Godot gives browser-mapped pads a shared name. The browser ID can still identify the layout.
		var pad := JavaScriptBridge.get_interface("navigator").getGamepads()[device] as JavaScriptObject
		if pad:
			raw_name = str(pad.id)
			var normalized := raw_name.to_lower()
			var vendor_tag := "vendor: "
			var tag_start := normalized.find(vendor_tag)
			var code := normalized.substr(tag_start + vendor_tag.length(), 4) if tag_start >= 0 else normalized.get_slice("-", 0)
			if code.is_valid_hex_number():
				vendor = code.hex_to_int()
	return detect_layout("%s %s" % [name, raw_name], vendor)


static func detect_layout(name: String, vendor: int) -> Layout:
	var description := name.to_lower()
	if (
		vendor == 0x054c or "playstation" in description or "dualsense" in description
		or "dualshock" in description or "ps3 controller" in description
		or "ps4 controller" in description or "ps5 controller" in description
	):
		return Layout.PLAYSTATION
	if "gamecube" in description:
		return Layout.GENERIC
	if vendor == 0x057e or "nintendo" in description or "switch" in description or "joy-con" in description:
		return Layout.NINTENDO
	if vendor in [0x045e, 0x28de] or "xbox" in description or "x-box" in description or "xinput" in description:
		return Layout.XBOX
	return Layout.GENERIC
