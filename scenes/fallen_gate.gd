extends Node2D
const Route = preload("res://world/fallen_route.gd")
const Fighter = preload("res://combat/fighter.gd")
const Inputs = preload("res://scenes/player_inputs.gd")
const art := "res://art/fallen/"
const FLOOR = preload(art + "floor.png")
const FLOOR_PLAIN = preload(art + "floor_plain.png")
const GRATE = preload(art + "grate.png")
const STEP_EXIT = preload(art + "exit.png")
const WALL = preload(art + "wall.png")
const RAIL = preload(art + "gate.png")
const COFFER = preload(art + "chest.png")
const OPEN_COFFER = preload(art + "chest_open.png")
const TORCHES := [preload(art + "torch0.png"), preload(art + "torch1.png")]
const SENTINEL = preload(art + "sentinel.png")
const BORIN = preload(art + "borin.png")
const TORCH_SPOTS := [Vector2(112,96),Vector2(271,40),Vector2(431,128),Vector2(592,96),Vector2(624,176),Vector2(160,209),Vector2(387,209)]

var route := Route.new()
var font := ThemeDB.fallback_font
var clock := 0

func _ready() -> void:
	Inputs.install()

func _physics_process(_dt: float) -> void:
	if Input.is_action_just_pressed("switch_profile"):
		route = Route.new()
	var heading := Input.get_vector("move_left","move_right","move_up","move_down")
	var action := ""
	for id in ["heavy","light","dodge","interact"]:
		if Input.is_action_just_pressed(id):
			action = id
			break
	route.step(heading,action,Input.is_action_pressed("guard"))
	clock += 1
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360),Color("#101219"))
	for y in Route.TILES.size():
		for x in Route.TILES[y].length():
			var p := Vector2(x*32,y*32)
			var t: String = Route.TILES[y][x]
			if t == "#":
				draw_texture(WALL,p,Color(0.65,0.61,0.60) if (x+y)%6 < 1 else Color(0.49,0.47,0.49))
			else:
				draw_texture(FLOOR if y in [1,5,8] and (x+y)%3 != 2 else FLOOR_PLAIN,p,Color(0.70,0.66,0.71))
			if t == "D":
				if route.shortcut_open:
					draw_rect(Rect2(p+Vector2(2,5),Vector2(28,3)),Color("#82716a"))
				else:
					draw_texture(RAIL,p)
			if t == "G":
				draw_texture(GRATE,p,Color(0.76,0.70,0.68))
			if t == "E":
				draw_texture(STEP_EXIT,p)
	for p in TORCH_SPOTS:
		torch_at(p)
	draw_rect(Rect2(Route.WINCH+Vector2(-10,5),Vector2(20,4)),Color("#222025"))
	draw_rect(Rect2(Route.WINCH+Vector2(-9,-7),Vector2(18,13)),Color("#51464a"))
	draw_line(Route.WINCH+Vector2(-5,3),Route.WINCH+Vector2(4,-13),Color("#b59a6c"),3)
	draw_texture(OPEN_COFFER if route.claimed else COFFER,Route.CHEST-Vector2(16,19))
	var player: Vector2 = route.player.round()
	var enemy: Vector2 = route.enemy.round()
	if route.foe_state == Route.Sentry.WINDUP:
		var end := enemy + route.foe_direction * 58.0
		draw_line(enemy,end.round(),Color("#8c4734"),6)
		draw_line(enemy,end.round(),Color("#ffc778"),2 if clock%12 < 7 else 1)
	if route.foe_state != Route.Sentry.DEAD and enemy.y < player.y:
		draw_foe(enemy)
	draw_borin(player)
	if route.foe_state != Route.Sentry.DEAD and enemy.y >= player.y:
		draw_foe(enemy)
	if route.foe_state == Route.Sentry.DEAD:
		draw_texture_rect(SENTINEL,Rect2(enemy-Vector2(14,9),Vector2(28,12)),false,Color("#656071"))
	hud()

func torch_at(p: Vector2) -> void:
	var flicker := int((clock/5+int(p.x))%5)
	draw_circle(p+Vector2(0,3),20+flicker,Color(0.65,0.24,0.02,0.07),true,-1,false)
	draw_circle(p+Vector2(0,2),12+flicker,Color(0.86,0.32,0.04,0.12),true,-1,false)
	draw_texture(TORCHES[int((clock/8+int(p.x))%2)],p-Vector2(16,16))

func draw_foe(p: Vector2) -> void:
	var shade := Color.WHITE
	if route.hit_flash > 0: shade = Color("#ffab81")
	elif route.block_flash > 0: shade = Color("#afc9d1")
	elif route.foe_state == Route.Sentry.STAGGER: shade = Color("#c1aaaa")
	draw_texture_rect(SENTINEL,Rect2(p-Vector2(32,49),Vector2(64,64)),false,shade)
	if route.foe_state == Route.Sentry.STAGGER or route.foe_hp < 65:
		draw_rect(Rect2(p-Vector2(16,48),Vector2(32,3)),Color("#25171a"))
		draw_rect(Rect2(p-Vector2(16,48),Vector2(roundi(32.0*route.foe_hp/65.0),3)),Color("#c16557"))

func draw_borin(p: Vector2) -> void:
	var d: Vector2 = route.fighter.facing
	var frame := 0
	if absf(d.x) > absf(d.y):
		frame = 4 if d.x > 0.0 else 1
	elif d.y < 0.0:
		frame = 2
	if route.fighter.phase in [Fighter.Phase.WINDUP,Fighter.Phase.ACTIVE] and d.y > 0.35:
		frame = 3
	var bob := 1 if (route.walk_ticks%12 < 5) else 0
	var at := p-Vector2(36,65+bob)
	var dst := Rect2(at,Vector2(72,72))
	draw_texture_rect_region(BORIN,dst,Rect2(Vector2(frame*72,0),Vector2(72,72)))
	if route.fighter.phase == Fighter.Phase.ACTIVE:
		var theta := d.angle()
		draw_arc(p,route.fighter.profile.reach_px[route.fighter.power],theta-0.54,theta+0.54,14,Color("#f6bf83"),2,false)
	if route.fighter.phase == Fighter.Phase.GUARD:
		draw_line(p+d*21+d.orthogonal()*12,p+d*21-d.orthogonal()*11,Color("#afc6cc"),2)

func hud() -> void:
	# 320px playfield + 40px HUD, with a restrained objective header above the wall.
	draw_rect(Rect2(0,0,640,26),Color("#17181e"))
	draw_rect(Rect2(0,25,640,1),Color("#665350"))
	draw_string(font,Vector2(14,19),"FALLEN GATE  /  COURIER BARRACKS",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("#e4c8a3"))
	var advice: String = route.hint()
	draw_string(font,Vector2(624-font.get_string_size(advice,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x,18),advice,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#d0ae7c"))
	draw_rect(Rect2(0,320,640,40),Color("#17181e"))
	draw_rect(Rect2(0,320,640,1),Color("#665350"))
	draw_rect(Rect2(14,331,102,5),Color("#40282f"))
	draw_rect(Rect2(15,332,route.fighter.hp,3),Color("#c06152"))
	draw_rect(Rect2(14,342,102,5),Color("#344038"))
	draw_rect(Rect2(15,343,route.fighter.stamina,3),Color("#a0aa6b"))
	draw_string(font,Vector2(130,343),route.status,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#e4c8a3"))
	if route.returned or route.fighter.hp <= 0:
		draw_rect(Rect2(145,126,350,97),Color(0.10,0.10,0.14,0.96))
		draw_rect(Rect2(145,126,350,97),Color("#977e60"),false,1)
		draw_string(font,Vector2(163,164),"Courier’s cache recovered" if route.returned else "Borin fell at the gate",HORIZONTAL_ALIGNMENT_LEFT,-1,25,Color("#e4c8a3"))
		draw_string(font,Vector2(165,197),"Q / START to retry the internal route",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#c9b394"))
