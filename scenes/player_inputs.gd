extends RefCounted
const KEYS := {"move_left": KEY_A,"move_right": KEY_D,"move_up": KEY_W,"move_down": KEY_S,"light":KEY_J,"heavy":KEY_K,"guard":KEY_L,"dodge":KEY_SPACE,"switch_profile":KEY_Q,"interact":KEY_E,"enter_gallery":KEY_R,"homecoming":KEY_H,"field_pack":KEY_I,"bell_dressing":KEY_C,"mine_lift":KEY_T}
const BUTTONS := {"light":JOY_BUTTON_X,"heavy":JOY_BUTTON_Y,"guard":JOY_BUTTON_LEFT_SHOULDER,"dodge":JOY_BUTTON_A,"switch_profile":JOY_BUTTON_START,"interact":JOY_BUTTON_B,"enter_gallery":JOY_BUTTON_RIGHT_SHOULDER,"homecoming":JOY_BUTTON_BACK,"field_pack":JOY_BUTTON_RIGHT_STICK,"bell_dressing":JOY_BUTTON_LEFT_STICK,"mine_lift":JOY_BUTTON_DPAD_RIGHT}

static func install() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			return
		InputMap.add_action(action)
		var key := InputEventKey.new()
		key.physical_keycode = KEYS[action]
		InputMap.action_add_event(action,key)
	for action: String in BUTTONS:
		var event := InputEventJoypadButton.new()
		event.button_index = BUTTONS[action]
		InputMap.action_add_event(action,event)
	var axis := [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y,JOY_AXIS_LEFT_Y]
	var dirs := ["move_left","move_right","move_up","move_down"]
	for i in range(4):
		var motion := InputEventJoypadMotion.new()
		motion.axis = axis[i]
		motion.axis_value = -1.0 if i % 2 == 0 else 1.0
		InputMap.action_add_event(dirs[i],motion)
