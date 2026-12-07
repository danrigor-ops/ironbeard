extends "res://world/fallen_route.gd"
## The cursed eye marks an exposed stone, not the player; the warning never tracks.
const MAP := [
	"####################",
	"#....##..#......#..#",
	"#........#....O...X#",
	"#...##...#.........#",
	"#.......MMMMMMM....#",
	"#.......MMMMMMM....#",
	"#..#.....#.....#...#",
	"#......V.D.S.#.....#",
	"#.E......#.........#",
	"####################",
]
const ENTRY := Vector2(80,272)
const EYE := Vector2(464,80)
const VESSEL := Vector2(240,240)
const SHORTCUT := Vector2(304,240)
const SERVICE_DOOR := Vector2(368,240)
const OUTLET := Vector2(592,80)
const WARN := 30
const LINGER := 12
const REST := 26
enum Cast { WATCH, MARK, FLASH, RESTING }
var wings_door := ""
var phase := Cast.WATCH
var clock_left := 0
var marked := Vector2i(-1,-1)

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "The Ash Eye brands exposed paving. Move off the mark or unbind it."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	return "#" if t == "S" and not shortcut_open else t

func cell_at(point: Vector2) -> Vector2i:
	return Vector2i((point/32.0).floor())

func mark_rect() -> Rect2:
	return Rect2(Vector2(marked*32),Vector2(32,32))

func burns(point: Vector2) -> bool:
	return mark_rect().grow(5.0).has_point(point)

func step(heading: Vector2, action := "", guard := false) -> void:
	if fighter.hp <= 0 or returned:
		return
	super.step(heading,action,guard)
	if returned or shortcut_open:
		return
	match phase:
		Cast.WATCH:
			var cell := cell_at(player)
			if tile(cell) == "M":
				marked = cell
				phase = Cast.MARK
				clock_left = WARN
				status = "The stone is marked. Leave the outlined square."
		Cast.MARK:
			clock_left -= 1
			if clock_left <= 0:
				phase = Cast.FLASH
				clock_left = LINGER
				if burns(player):
					fighter.take_damage(26,Vector2.ZERO)
				status = "The mark breaks. The Eye needs time to kindle another."
		Cast.FLASH:
			clock_left -= 1
			if clock_left <= 0:
				phase = Cast.RESTING
				clock_left = REST
		Cast.RESTING:
			clock_left -= 1
			if clock_left <= 0:
				phase = Cast.WATCH
				marked = Vector2i(-1,-1)

func restore_unbound() -> void:
	shortcut_open = true
	phase = Cast.WATCH
	clock_left = 0
	marked = Vector2i(-1,-1)
	status = "Ash Eye unbound. The lower service passage is open."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to Emberforge"
	if player.distance_to(ENTRY) < 31.0:
		return "E / B: Back to Emberforge"
	if player.distance_to(VESSEL) < 29.0:
		return "Binding vessel: silent" if shortcut_open else "E / B: Unbind the Ash Eye"
	if shortcut_open and player.distance_to(SERVICE_DOOR) < 31.0:
		return "E / B: Enter the wings via service"
	if player.distance_to(OUTLET) < 35.0:
		return "E / B: Enter the inner postern"
	if phase == Cast.MARK:
		return "ASH MARK  /  Keep moving"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 31.0:
		returned = true
	elif player.distance_to(VESSEL) < 29.0 and not shortcut_open:
		restore_unbound()
	elif shortcut_open and player.distance_to(SERVICE_DOOR) < 31.0:
		wings_door = "service"
	elif player.distance_to(OUTLET) < 35.0:
		wings_door = "postern"
