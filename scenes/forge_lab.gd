extends Node2D
## Internal combat test instrument, deliberately not production artwork.
const ARMOUR_ICON = preload("res://art/vendor/spritecook/armour.png")
const Fighter = preload("res://combat/fighter.gd")
const WEAPONS := [preload("res://combat/vanguard.tres"), preload("res://combat/berserker.tres"), preload("res://combat/guardian.tres")]
const KEYS := {"move_left": KEY_A,"move_right": KEY_D,"move_up": KEY_W,"move_down": KEY_S,"light":KEY_J,"heavy":KEY_K,"guard":KEY_L,"dodge":KEY_SPACE,"switch_profile":KEY_Q}
const BUTTONS := {"light":JOY_BUTTON_X,"heavy":JOY_BUTTON_Y,"guard":JOY_BUTTON_LEFT_SHOULDER,"dodge":JOY_BUTTON_A,"switch_profile":JOY_BUTTON_START}

var fighter := Fighter.new(WEAPONS[0])
var selected := 0
var at := Vector2(232,186)
var target := Vector2(378,188)
var target_hp := 140
var target_tick := 0
var status := "Move into reach. A sparring arm strikes when you stand near."
var font := ThemeDB.fallback_font

func _ready() -> void:
	for action: String in KEYS:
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

func _physics_process(dt: float) -> void:
	if Input.is_action_just_pressed("switch_profile"):
		selected = (selected + 1) % WEAPONS.size()
		fighter = Fighter.new(WEAPONS[selected])
		target_hp = 140
		target_tick = 0
		at = Vector2(232,186)
		status = str(WEAPONS[selected].label)
	var heading := Input.get_vector("move_left","move_right","move_up","move_down")
	fighter.aim(heading)
	fighter.guard(Input.is_action_pressed("guard"))
	if Input.is_action_just_pressed("heavy"): fighter.attack(1)
	elif Input.is_action_just_pressed("light"): fighter.attack(0)
	if Input.is_action_just_pressed("dodge"): fighter.dodge(heading)
	var motion := fighter.facing if fighter.phase == Fighter.Phase.DODGE else heading
	if fighter.hp > 0:
		at = (at + motion * dt * 115.0 * fighter.move_scale()).clamp(Vector2(48,100),Vector2(590,267))
	if target_hp > 0 and fighter.hp > 0:
		var damage := fighter.strike(target - at,1)
		if damage > 0:
			target_hp = maxi(0,target_hp - damage)
			status = "Sparring arm: %d damage" % damage
		if target_hp > 0 and (target.distance_to(at) < 86.0 or target_tick >= 45):
			target_tick = (target_tick + 1) % 90
			if target_tick == 72 and target.distance_to(at) < 63.0:
				status = fighter.take_damage(18,target - at).capitalize()
	fighter.step()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360),Color("#171a22"))
	draw_rect(Rect2(32,88,576,198),Color("#272832"))
	draw_rect(Rect2(32,88,576,198),Color("#58525c"),false,2)
	var p := at.round()
	draw_rect(Rect2(p - Vector2(16,14),Vector2(32,28)),Color("#8c8a91"))
	draw_line(p,p+fighter.facing*23,Color("#f7dab6"),2)
	if fighter.phase == Fighter.Phase.ACTIVE:
		draw_arc(p,fighter.profile.reach_px[fighter.power],fighter.facing.angle()-0.65,fighter.facing.angle()+0.65,14,Color("#eeae68"),2)
	var clang := target_tick >= 45 and target_tick < 72
	draw_rect(Rect2(target - Vector2(15,16),Vector2(30,32)),Color("#c47b4a") if clang else Color("#6e5d58"))
	draw_string(font,Vector2(36,40),"IRONBEARD    /    INTERNAL COMBAT LAB",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#f3deba"))
	draw_rect(Rect2(572,34,32,32),Color("#292632"))
	draw_texture(ARMOUR_ICON,Vector2(577,40))
	draw_string(font,Vector2(36,65),"%s  |  HP %s  |  STAMINA %s  |  TARGET %s" % [fighter.profile.label,fighter.hp,fighter.stamina,target_hp],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#c8b799"))
	draw_string(font,Vector2(36,311),status,HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#f3deba"))
	draw_string(font,Vector2(36,340),"WASD / STICK     J / X LIGHT     K / Y HEAVY     L / LB GUARD     SPACE / A DODGE     Q / START SWAP",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#c8b799"))
