extends Node2D
## Internal combat test instrument, deliberately not production artwork.
const ARMOUR_ICON = preload("res://art/vendor/spritecook/armour.png")
const HeroKit = preload("res://combat/hero_kit.gd")
const Fighter = preload("res://combat/fighter.gd")
const WEAPONS := [preload("res://combat/vanguard.tres"), preload("res://combat/berserker.tres"), preload("res://combat/guardian.tres")]
const TARGET = preload("res://art/fallen/sentinel.png")
const Motion = preload("res://art/borin_motion.gd")
const BORIN = preload("res://art/fallen/borin_motion.png")
const Inputs = preload("res://scenes/player_inputs.gd")

var fighter := Fighter.new(WEAPONS[0])
var selected := 0
var at := Vector2(232,186)
var target := Vector2(378,188)
var target_hp := 140
var target_tick := 0
var status := "Move into reach. A sparring arm strikes when you stand near."
var font := ThemeDB.fallback_font
var steps := 0
var moving := false

func _ready() -> void:
	Inputs.install()

func _physics_process(dt: float) -> void:
	if Input.is_action_just_pressed("switch_profile"):
		selected = (selected + 1) % WEAPONS.size()
		fighter = Fighter.new(WEAPONS[selected],Fighter.Fittings.NONE,Fighter.Gear.NONE,0,HeroKit.IDS[selected])
		target_hp = 140
		target_tick = 0
		at = Vector2(232,186)
		status = "%s equipped." % WEAPONS[selected].label
	var heading := Input.get_vector("move_left","move_right","move_up","move_down")
	fighter.aim(heading)
	fighter.guard(Input.is_action_pressed("guard"))
	if Input.is_action_just_pressed("heavy"): fighter.attack(1)
	elif Input.is_action_just_pressed("light"): fighter.attack(0)
	if Input.is_action_just_pressed("dodge"): fighter.dodge(heading)
	var motion := fighter.facing if fighter.phase == Fighter.Phase.DODGE else heading
	moving = not motion.is_zero_approx() and fighter.hp > 0
	steps += int(moving)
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
	var kit := fighter.kit
	if kit.id == HeroKit.BORIN:
		draw_texture_rect_region(BORIN,Rect2(p-Vector2(36,57),Vector2(72,72)),Motion.frame(fighter,moving,steps))
	else:
		# This debug marker is deliberately not exposed as a field character sprite.
		var tone := Color("#cd8060") if kit.id == HeroKit.DURGAN else Color("#76b9ac")
		draw_rect(Rect2(p-Vector2(16,14),Vector2(32,28)),tone)
		draw_line(p,p+fighter.facing*23,Color("#f7dab6"),2)
	if kit.ward:
		draw_arc(p,24,0,TAU,18,Color("#8ed2c7"),1,false)
	if fighter.phase == Fighter.Phase.ACTIVE:
		draw_arc(p,fighter.profile.reach_px[fighter.power],fighter.facing.angle()-0.65,fighter.facing.angle()+0.65,14,Color("#eeae68"),2)
	var clang := target_tick >= 45 and target_tick < 72
	draw_texture_rect(TARGET,Rect2(target-Vector2(27,43),Vector2(54,54)),false,Color("#ffb084") if clang else Color("#c6b6a8"))
	if clang:
		draw_line(target,(target+(at-target).normalized()*62).round(),Color("#d29162"),2,false)
	draw_string(font,Vector2(36,40),"IRONBEARD    /    INTERNAL COMBAT LAB",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#f3deba"))
	draw_rect(Rect2(572,34,32,32),Color("#292632"))
	draw_texture(ARMOUR_ICON,Vector2(577,40))
	draw_string(font,Vector2(36,62),"%s  /  %s" % [HeroKit.NAMES[kit.id],HeroKit.ROLES[kit.id]],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#e6ceb0"))
	draw_string(font,Vector2(36,80),"%s   •   HP %s   •   STAMINA %s   •   TARGET %s" % [fighter.profile.label,fighter.hp,fighter.stamina,target_hp],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#c8b799"))
	draw_string(font,Vector2(45,111),HeroKit.TIPS[kit.id],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#e2cebb"))
	if kit.id == HeroKit.DURGAN:
		draw_string(font,Vector2(45,138),"FURY",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#eab498"))
		for i in range(HeroKit.FULL_FURY):
			draw_rect(Rect2(88+i*19,128,14,11),Color("#d47d54") if i < kit.fury else Color("#51424b"))
	elif kit.id == HeroKit.THRAIN:
		draw_string(font,Vector2(45,138),"WARD INSCRIBED" if kit.ward else "WARD EMPTY",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#8ed2c7"))
	draw_string(font,Vector2(36,306),status,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#f3deba"))
	if not kit.cue.is_empty():
		draw_string(font,Vector2(36,324),kit.cue,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#cba48c"))
	draw_string(font,Vector2(36,345),"WASD / STICK     J / X LIGHT     K / Y HEAVY     L / LB GUARD     SPACE / A DODGE     Q / START SWAP",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#c8b799"))
