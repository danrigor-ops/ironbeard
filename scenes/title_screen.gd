extends Node2D
## Front door for the current single-checkpoint development build.
const Game = preload("res://scenes/fallen_gate.tscn")
const Inputs = preload("res://scenes/player_inputs.gd")
const Store = preload("res://progression/checkpoint_store.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const HeroArt = preload("res://art/hero_motion.gd")
const Kit = Ledger.Kit
const WALL = preload("res://art/fallen/wall.png")
const DOOR = preload("res://art/fallen/gate.png")
const TORCH := [preload("res://art/fallen/torch0.png"), preload("res://art/fallen/torch1.png")]
const AXE = preload("res://art/vendor/spritecook/axe.png")
const SCROLL = preload("res://art/vendor/spritecook/scroll.png")
const INK := Color("#111316")
const GOLD := Color("#f1c680")
const PALE := Color("#e9ddc5")
const MUTED := Color("#b8ac9e")
const BEATS := [
	["THE FORGE ANSWERED", "Forty winters after the Fallen Gate went dark,", "the royal forge answered Ironhold's signal.", "Then it rang one bell too many."],
	["THE COURIER NEVER DID", "A courier went below to find who rang it.", "Three nights later, the gate sent his lantern back.", "It was still warm."],
	["EXPEDITION BRIEF", "Find the courier’s cache in the barracks.", "The service winch opens the freight passage.", "If the watch still stands, read the swing before you strike."]
]
# 7×9 engraved display lettering, drawn on the same pixel grid as the scenery.
const LOGO := {
	"I":["#######","#######","..###..","..###..","..###..","..###..","..###..","#######","#######"],
	"R":["######.","#######","##...##","##...##","######.","#####..","##.###.","##..###","##...##"],
	"O":[".#####.","#######","##...##","##...##","##...##","##...##","##...##","#######",".#####."],
	"N":["##...##","###..##","###..##","####.##","##.####","##.####","##..###","##..###","##...##"],
	"B":["######.","#######","##...##","##...##","######.","#######","##...##","#######","######."],
	"E":["#######","#######","##.....","##.....","######.","######.","##.....","#######","#######"],
	"A":[".#####.","#######","##...##","##...##","#######","#######","##...##","##...##","##...##"],
	"D":["######.","#######","##...##","##...##","##...##","##...##","##...##","#######","######."]
}
enum Page { MENU, MANUAL, INTRO, HERO }

var save_path := "user://ironbeard_checkpoint.json"
var context_scene: Node2D
var page := Page.MENU
var choice := 0
var intro_line := 0
var hero_index := 0
var hero := Kit.BORIN
var can_continue := false
var slot_blocked := false
var notice := ""
var leaving := false
var age := 0.0
var font := ThemeDB.fallback_font

func _ready() -> void:
	Inputs.install()
	var store := Store.new(save_path)
	var saved := store.load_checkpoint()
	can_continue = not saved.is_empty()
	if can_continue:
		hero = saved.hero
	notice = store.issue
	slot_blocked = not can_continue and not notice.is_empty()
	choice = 1 if slot_blocked else 0

func _process(delta: float) -> void:
	age = fmod(age+delta,96.0)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if leaving or not event.is_pressed() or event.is_echo():
		return
	var key := event as InputEventKey
	var joy := event as InputEventJoypadButton
	var back := event.is_action_pressed("ui_cancel") or (key != null and key.physical_keycode == KEY_Q)
	# B is the existing expedition interact button; here it advances rather than cancelling.
	if joy != null and joy.button_index == JOY_BUTTON_B:
		back = false
	var accept := event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or (joy != null and joy.button_index in [JOY_BUTTON_A,JOY_BUTTON_START])
	if back and page != Page.MENU:
		if page == Page.INTRO:
			request_launch()
		else:
			page = Page.MENU
		get_viewport().set_input_as_handled()
	elif page == Page.HERO and (
		event.is_action_pressed("move_left") or event.is_action_pressed("move_right")
		or event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right")
		or (joy != null and joy.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT])):
		var to_left := event.is_action_pressed("move_left") or event.is_action_pressed("ui_left") or (joy != null and joy.button_index == JOY_BUTTON_DPAD_LEFT)
		hero_index = posmod(hero_index+(-1 if to_left else 1),Kit.IDS.size())
		get_viewport().set_input_as_handled()
	elif page == Page.MENU and (
		event.is_action_pressed("move_up") or event.is_action_pressed("move_down")
		or event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")
		or (joy != null and joy.button_index in [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN])):
		if not slot_blocked:
			choice = 1-choice
		get_viewport().set_input_as_handled()
	elif accept:
		get_viewport().set_input_as_handled()
		match page:
			Page.MENU:
				if choice == 1:
					page = Page.MANUAL
				elif can_continue:
					request_launch()
				elif not slot_blocked:
					page = Page.HERO
			Page.MANUAL:
				page = Page.MENU
			Page.HERO:
				hero = Kit.IDS[hero_index]
				page = Page.INTRO
				intro_line = 0
			Page.INTRO:
				intro_line += 1
				if intro_line >= BEATS.size():
					request_launch()

func request_launch() -> void:
	if leaving or slot_blocked:
		return
	if not can_continue:
		var store := Store.new(save_path)
		# Recheck at launch; a save may have appeared while the brief was open.
		if not store.load_checkpoint().is_empty() or not store.issue.is_empty():
			notice = store.issue if not store.issue.is_empty() else "A checkpoint appeared. Reopen the title to Continue."
			page = Page.MENU
			slot_blocked = true
			choice = 1
			return
		if not store.save_checkpoint(Ledger.new_run(hero)):
			notice = store.issue
			page = Page.HERO
			return
	leaving = true
	# The triggering key must not also fire an action in the new field scene.
	set_process_unhandled_input(false)
	launch.call_deferred()

func launch() -> void:
	context_scene = Game.instantiate()
	context_scene.save_path = save_path
	context_scene.ignore_launch_input = true
	var tree := get_tree()
	tree.root.add_child(context_scene)
	if tree.current_scene == self:
		tree.current_scene = context_scene
	queue_free()

func text_at(at: Vector2, value: String, size: int, color := PALE) -> void:
	draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func centered(y: int, value: String, size: int, color := PALE) -> void:
	text_at(Vector2(roundf(320.0-font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2),y),value,size,color)

func panel(r: Rect2) -> void:
	draw_rect(r.grow(2),Color("#131215"))
	draw_rect(r,Color("#514037"))
	draw_rect(r.grow(-1),Color("#251f23"))
	draw_rect(r.grow(-4),INK)
	draw_rect(r.grow(-4),Color("#75604b"),false)

func wordmark() -> void:
	var face := [Color("#f7d5a0"),Color("#dca971"),Color("#9c6b46")]
	for layer in range(2):
		for i in range(9):
			var glyph: Array = LOGO["IRONBEARD"[i]]
			for y in range(9):
				for x in range(7):
					if glyph[y][x] != "#":
						continue
					var at := Vector2(138+i*41+x*5,68+y*5)
					if layer == 0:
						draw_rect(Rect2(at+Vector2(-1,-1),Vector2(7,10)),Color("#120e13"))
					else:
						draw_rect(Rect2(at,Vector2(5,5)),face[mini(floori(y/3.0),2)])
						if y == 0 or glyph[y-1][x] == ".":
							draw_rect(Rect2(at,Vector2(5,1)),Color("#ffe0a8"))
						if x == 6 or glyph[y][x+1] == ".":
							draw_rect(Rect2(at+Vector2(4,1),Vector2(1,4)),Color("#975e3e"))

func backdrop() -> void:
	draw_rect(Rect2(0,0,640,360),Color("#1c2027"))
	# Negative space around an iron portcullis and the reused 32 px quarry masonry.
	for row in range(11):
		var opening := 56 if row < 2 else (104 if row < 3 else (150 if row < 4 else 184))
		for col in range(20):
			var center := col*32+16
			var d := absi(center-320)
			if d >= opening:
				var shade := 0.42 if (row+col*3)%5 == 0 else 0.33
				draw_texture_rect(WALL,Rect2(col*32,row*32,32,32),false,Color(shade,shade*0.97,shade,1))
	for x in range(148,493,32):
		draw_texture_rect(DOOR,Rect2(x,128,32,160),true,Color("#282937"))
	draw_rect(Rect2(0,284,640,76),Color("#151518"))
	for i in range(9):
		var width := 130+i*54
		draw_rect(Rect2((640-width)*0.5,284+i*8,width,2),Color("#2f282b"))
	for x in [102,506]:
		draw_rect(Rect2(x-21,99,70,132),Color(0.45,0.22,0.12,0.075))
		draw_texture_rect(TORCH[int(age*6)%2],Rect2(x,127,32,32),false,Color("#ffe3b7"))
	for i in range(22):
		var rise := posmod(int(age*16)+i*37,118)
		var x := (93 if i%2 == 0 else 516)+posmod(i*47+(rise >> 2),48)
		var color := Color("#d2874d") if i%3 == 0 else Color("#8f5136")
		color.a = 1.0-float(rise)/120.0
		draw_rect(Rect2(x,204-rise,2,2),color)
	draw_rect(Rect2(8,8,624,344),Color("#8c6b4d"),false)
	draw_rect(Rect2(12,12,616,336),Color("#473a33"),false)

func _draw() -> void:
	backdrop()
	match page:
		Page.MENU:
			centered(52,"THE IRONSPINE CHRONICLE",12,MUTED)
			wordmark()
			centered(142,"K I N G D O M   B E N E A T H",16,PALE)
			draw_rect(Rect2(211,154,218,1),Color("#a8774b"))
			panel(Rect2(182,178,276,102))
			for i in range(2):
				var y := 188+i*40
				if choice == i:
					draw_rect(Rect2(196,y,248,35),Color("#402c27"))
					draw_rect(Rect2(196,y,2,35),GOLD)
				draw_texture_rect(AXE if i == 0 else SCROLL,Rect2(206,y+2,28,28),false)
				var entry := ("Continue" if can_continue else ("Checkpoint unavailable" if slot_blocked else "New Expedition")) if i == 0 else "Field Manual"
				text_at(Vector2(246,y+24),entry,16,MUTED if i == 0 and slot_blocked else PALE)
			centered(301,notice if not notice.is_empty() else (Kit.NAMES[hero]+"  •  Fallen Gate" if can_continue else "Fallen Gate Expedition"),13,MUTED)
			centered(329,"W/S or ↑/↓  Select     E / Enter / A / B  Confirm",13,GOLD)
		Page.MANUAL:
			panel(Rect2(109,65,422,227))
			centered(97,"FIELD MANUAL",22,GOLD)
			var rows := ["Move                        WASD / Left stick","Light / Heavy         J / K    •    X / Y","Guard / Dodge       L / Space    •    LB / A","Use / Field Pack     E / I    •    B / R3","Hold guard just before contact to punish a stagger.","Roll or move out of marked floor attacks.","Journal: Open the Field Pack, then press K / Y."]
			for i in range(rows.size()):
				text_at(Vector2(135,130+i*24),rows[i],14,PALE if i < 4 else MUTED)
			centered(320,"E / Enter / A / B  Return   ·   Q / Esc  Back",13,GOLD)
		Page.HERO:
			panel(Rect2(40,59,560,234))
			centered(91,"CHOOSE YOUR DWARF",22,GOLD)
			for i in range(Kit.IDS.size()):
				var id: String = Kit.IDS[i]
				var x := 56+i*177
				draw_rect(Rect2(x,106,174,112),Color("#472f29") if i == hero_index else Color("#29232a"))
				draw_rect(Rect2(x,106,174,112),GOLD if i == hero_index else MUTED,false)
				draw_texture_rect_region(HeroArt.texture(id),Rect2(x+51,111,72,72),Rect2(0,0,72,72))
				var name: String = Kit.NAMES[id]
				text_at(Vector2(x+roundf((174-font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x)*0.5),194),name,13)
				var role: String = Kit.ROLES[id]
				text_at(Vector2(x+roundf((174-font.get_string_size(role,HORIZONTAL_ALIGNMENT_LEFT,-1,10).x)*0.5),209),role,10,GOLD)
			centered(242,Kit.TIPS[Kit.IDS[hero_index]],12,PALE)
			if Kit.IDS[hero_index] == Kit.DURGAN:
				centered(259,"At full Fury, your next heavy hit does extra damage.",12,PALE)
			centered(275,"Your dwarf is locked to this checkpoint.",12,MUTED)
			centered(320,notice if not notice.is_empty() else "A/D or ←/→  Select   ·   E / Enter / A / B  Confirm   ·   Q / Esc  Back",13,GOLD)
		Page.INTRO:
			var safe_line := mini(intro_line,BEATS.size()-1)
			var beat: Array = BEATS[safe_line]
			panel(Rect2(75,92,490,167))
			centered(126,Kit.NAMES[hero].to_upper() if safe_line == 2 else beat[0],22,GOLD)
			for i in range(1,4):
				centered(150+i*24,beat[i],15,PALE)
			centered(285,"%d / %d" % [safe_line+1,BEATS.size()],13,MUTED)
			centered(320,"E / Enter / A / B  Advance   ·   Q / Esc  Skip",13,GOLD)
