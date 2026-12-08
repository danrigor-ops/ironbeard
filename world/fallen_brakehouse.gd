extends "res://world/fallen_route.gd"
## Optional service room. Cross on the cycle or take the sheltered path to the interlock.
const MAP := [
	"####################",
	"#...###....###.....#",
	"#......W...........#",
	"#....####...##.....#",
	"#......##..........#",
	"#.E..............A.#",
	"#.....###.##.......#",
	"#.......#..........#",
	"#..................#",
	"####################",
]
const ENTRY := Vector2(80,176)
const WHEEL := Vector2(240,80)
const ORDER := Vector2(560,176)
const LANE := Rect2(296,103,79,89)
const CYCLE := 100
const WARN := 54
const PULSE := 81
var tick := 0
var isolated := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "The brake kicks back when the teeth glow. There is an interlock upstairs."

func tile(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.y >= MAP.size() or c.x >= MAP[0].length():
		return "#"
	return MAP[c.y][c.x]

func restore_order() -> void:
	claimed = true
	isolated = true
	status = "The press is quiet. The crew order is already recovered."

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if isolated or returned or fighter.hp <= 0:
		return
	tick = (tick+1)%CYCLE
	if tick == PULSE and LANE.has_point(player):
		var result := fighter.take_damage(22,Vector2.ZERO)
		status = "Clean roll. The brake missed you." if result == "evaded" else "The brake kicked. A shield will not stop the floor."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to the lift"
	if player.distance_to(ENTRY) < 34:
		return "E / B: Return to the lift"
	if player.distance_to(WHEEL) < 34:
		return "Interlock engaged" if isolated else "E / B: Secure interlock"
	if player.distance_to(ORDER) < 34:
		return "E / B: Recover the order" if not claimed else "Dispatch drawer: empty"
	return "Keep off the glowing lane" if not isolated and tick >= WARN and tick < PULSE else ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34:
		returned = true
	elif player.distance_to(WHEEL) < 34 and not isolated:
		isolated = true
		status = "Interlock catches. The brake lane is safe."
	elif player.distance_to(ORDER) < 34 and not claimed:
		claimed = true
		isolated = true
		status = "Crown: Leave the injured. In the margin: Not one went home alone."
