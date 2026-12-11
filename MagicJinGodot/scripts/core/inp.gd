class_name Inp
extends RefCounted
# Input definito da codice: tastiera, mouse e gamepad.

static func _key(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.35)
	for k in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event(action, e)

static func _btn(action: String, b: int) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	InputMap.action_add_event(action, e)

static func _axis(action: String, axis: int, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	InputMap.action_add_event(action, e)

static func _mouse(action: String, b: int) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = b
	InputMap.action_add_event(action, e)

static func setup() -> void:
	_key("left", [KEY_LEFT, KEY_A])
	_key("right", [KEY_RIGHT, KEY_D])
	_key("up", [KEY_UP, KEY_W])
	_key("down", [KEY_DOWN, KEY_S])
	_key("jump", [KEY_SPACE, KEY_UP, KEY_W])
	_key("fire", [KEY_J, KEY_Z])
	_key("arcane", [KEY_K, KEY_X])
	_key("start", [KEY_ENTER, KEY_KP_ENTER])
	_key("pause", [KEY_P, KEY_ESCAPE])
	_key("mute", [KEY_M])
	_key("soul", [KEY_L, KEY_C])
	_key("dash", [KEY_SHIFT])
	_key("raise", [KEY_E, KEY_R])
	_axis("raise", JOY_AXIS_TRIGGER_LEFT, 1.0)
	_key("accept", [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE])
	_key("back", [KEY_ESCAPE, KEY_BACKSPACE, KEY_P])
	_btn("soul", JOY_BUTTON_Y)
	_btn("dash", JOY_BUTTON_RIGHT_SHOULDER)
	_key("arcano", [KEY_Q])                        # discesa: arcano a ricarica
	_btn("arcano", JOY_BUTTON_LEFT_SHOULDER)
	_key("use", [KEY_F])                           # discesa: forzieri, bancarelle, grimori, fontane
	_axis("dash", JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_btn("accept", JOY_BUTTON_A)
	_btn("back", JOY_BUTTON_B)
	_btn("back", JOY_BUTTON_START)
	_axis("left", JOY_AXIS_LEFT_X, -1.0)
	_axis("right", JOY_AXIS_LEFT_X, 1.0)
	_axis("up", JOY_AXIS_LEFT_Y, -1.0)
	_axis("down", JOY_AXIS_LEFT_Y, 1.0)
	_btn("left", JOY_BUTTON_DPAD_LEFT)
	_btn("right", JOY_BUTTON_DPAD_RIGHT)
	_btn("up", JOY_BUTTON_DPAD_UP)
	_btn("down", JOY_BUTTON_DPAD_DOWN)
	_btn("jump", JOY_BUTTON_A)
	_btn("fire", JOY_BUTTON_X)
	_btn("arcane", JOY_BUTTON_B)
	_btn("start", JOY_BUTTON_START)
	_btn("start", JOY_BUTTON_A)
	_btn("pause", JOY_BUTTON_START)
	_key("fire_m", [])
	_key("arcane_m", [])
	_key("soul_m", [])
	_mouse("fire_m", MOUSE_BUTTON_LEFT)
	_mouse("arcane_m", MOUSE_BUTTON_RIGHT)
	_mouse("soul_m", MOUSE_BUTTON_MIDDLE)
	_mouse("arcano", MOUSE_BUTTON_XBUTTON1)

static func held(a: String) -> bool:
	return Input.is_action_pressed(a)

static func pressed(a: String) -> bool:
	return Input.is_action_just_pressed(a)

static func released(a: String) -> bool:
	return Input.is_action_just_released(a)

static func mouse_event_active() -> bool:
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE)
