extends "res://world/fallen_route.gd"
## Two routes to the Echo Workshop. The short bridge surges; the dry stair
## remains usable even after damage, then the east grounding shoe clears the bridge.
const MAP := [
	"####################",
	"#........##....#...#",
	"#.......~~~~...#...#",
	"#........##........#",
	"#.E......##..G...X.#",
	"#...######...##....#",
	"#...#....##........#",
	"#...#.C..##....#...#",
	"#..................#",
	"####################",
]
const ENTRY := Vector2(80,144)
const COFFER := Vector2(208,240)
const SHOE := Vector2(432,144)
const OUTLET := Vector2(560,144)
const BRIDGE_RECT := Rect2(256,64,128,32)
const CYCLE := 170
const WARNING := 92
const LIVE := 126

var ticks := 0
var discharged := false
var workshop_requested := false
var surge_claimed := false
var mantle_requested := false
var mantle_taken := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "North bridge surges. The dry stair goes around to the south."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func warning() -> bool:
	return not discharged and ticks >= WARNING and ticks < LIVE

func live() -> bool:
	return not discharged and ticks >= LIVE

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if returned or fighter.hp <= 0 or discharged:
		return
	ticks = (ticks+1)%CYCLE
	if ticks == 0:
		surge_claimed = false
	if live() and not surge_claimed and BRIDGE_RECT.has_point(player):
		var outcome := fighter.take_damage(18,Vector2.ZERO)
		if outcome == "hit":
			surge_claimed = true
			status = "Current bites. The south stair stays dry."

func hint() -> String:
	if player.distance_to(ENTRY) < 27.0:
		return "E / B: Back to the archive"
	if player.distance_to(SHOE) < 27.0:
		return "Bridge grounded" if discharged else "E / B: Ground the bridge"
	if player.distance_to(COFFER) < 27.0:
		return "Rack emptied" if mantle_taken else ("E / B: Recover the counterflow harness" if discharged else "Rack seals under pressure. Ground the bridge.")
	if player.distance_to(OUTLET) < 27.0:
		return "E / B: Enter the Echo Workshop"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 27.0:
		returned = true
	elif player.distance_to(SHOE) < 27.0 and not discharged:
		discharged = true
		status = "Bridge grounded. The return rack opened at the south-west stair." if not mantle_taken else "Bridge grounded. The grate is safe."
	elif discharged and not mantle_taken and player.distance_to(COFFER) < 27.0:
		mantle_requested = true
	elif player.distance_to(OUTLET) < 27.0:
		workshop_requested = true
