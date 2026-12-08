extends "res://world/fallen_route.gd"
## The upstream water level survives the room transition. Both courses reach the same gate.
const Sluice = preload("res://world/sunken_sluice.gd")
const MAP := [
	"####################",
	"#..##..~~~~~~..##..#",
	"#......CCCCCC...#..#",
	"#...##.~~~~~~......#",
	"#......~~~~~~.....X#",
	"#.E....DDDDDD.K....#",
	"#..#...~~~~~~...#..#",
	"#.....PBBBBBB......#",
	"#...#..~~~~~~.#....#",
	"####################",
]
const ENTRY := Vector2(80,176)
const BRIDGE_WINCH := Vector2(464,176)
const REFUGE := Vector2(208,240)
const SPILLWAY := Vector2(112,112)
const OUTLET := Vector2(592,144)
const TIDE_PERIOD := 140
const TIDE_WARN := 66
const TIDE_RISE := 86
const TIDE_END := 126
const CURRENT := Rect2(224,64,192,32)

var mode := Sluice.PRESSURE
var tide_tick := 0
var refuge_read := false
var memorial_requested := false
var spillway_requested := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "Watch the foam. The current pushes west. Guard to brace."

func configure(level: String, bridge: bool, record: bool) -> void:
	mode = level
	shortcut_open = bridge
	refuge_read = record
	if mode == Sluice.DRAINED:
		status = "The current has stopped. Take the lower street past the refuge."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	if t == "~" or (t == "C" and mode == Sluice.DRAINED) or (t in ["B","P"] and mode == Sluice.PRESSURE):
		return "#"
	return t

func surging() -> bool:
	return mode == Sluice.PRESSURE and tide_tick >= TIDE_RISE and tide_tick < TIDE_END

func warning() -> bool:
	return mode == Sluice.PRESSURE and tide_tick >= TIDE_WARN and tide_tick < TIDE_RISE

func step(heading: Vector2, action := "", guard := false) -> void:
	if fighter.hp <= 0 or returned:
		return
	var on_span := CURRENT.has_point(player)
	super.step(heading,action,guard)
	if not returned and surging() and (on_span or CURRENT.has_point(player)):
		# Guard is a reliable way to gain ground on a surge, not a stamina or roll check.
		var shove := 0.20 if fighter.phase == Fighter.Phase.GUARD else 2.14
		player = _slide(player,Vector2(-shove,0))
	tide_tick = (tide_tick+1)%TIDE_PERIOD

func hint() -> String:
	if player.distance_to(ENTRY) < 30.0:
		return "E / B: Back to Sluice Landing"
	if player.distance_to(BRIDGE_WINCH) < 30.0:
		return "Return bridge: lowered" if shortcut_open else "E / B: Lower the return bridge"
	if mode == Sluice.DRAINED and player.distance_to(REFUGE) < 29.0:
		return "E / B: Read the refuge wall"
	if player.distance_to(SPILLWAY) < 29.0:
		return "E / B: Enter the spillway refuge"
	if player.distance_to(OUTLET) < 35.0:
		return "E / B: Enter the memorial stair"
	if mode == Sluice.PRESSURE and player.y < 106 and player.x > 187 and player.x < 450:
		return "SURGE  /  Guard to brace" if surging() or warning() else "Slack water  /  Cross now"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 30.0:
		returned = true
	elif player.distance_to(BRIDGE_WINCH) < 30.0 and not shortcut_open:
		shortcut_open = true
		status = "Return bridge lowered. It clears either water level."
	elif mode == Sluice.DRAINED and player.distance_to(REFUGE) < 29.0:
		refuge_read = true
		status = "Someone scratched 41 names here. Not one appears on the royal memorial."
	elif player.distance_to(SPILLWAY) < 29.0:
		spillway_requested = true
	elif player.distance_to(OUTLET) < 35.0:
		memorial_requested = true
