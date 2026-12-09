extends "res://world/fallen_route.gd"
## One counterweight lowers either gangway. Each landing has a wheel, so
## changing a gangway never strands a dwarf on the central island.
const Sluice = preload("res://world/sunken_sluice.gd")
const MAP := [
	"####################",
	"#.....#......#.....#",
	"#.....A......#.....#",
	"#..W..#......#.....#",
	"#.....#..W...#..W..#",
	"#.E...#......#....X#",
	"#.....#......#.....#",
	"#.....#......B.....#",
	"#.....L..I...L.....#",
	"####################",
]
const ENTRY := Vector2(80,176)
const OUTLET := Vector2(592,176)
const WEST_WHEEL := Vector2(112,112)
const MID_WHEEL := Vector2(304,144)
const EAST_WHEEL := Vector2(528,144)
const NORTH_BRIDGE := Vector2(208,80)
const SOUTH_BRIDGE := Vector2(432,240)
const WEST_SILL := Vector2(208,272)
const EAST_SILL := Vector2(432,272)
const INSCRIPTION := Vector2(304,272)
const WHEELS := [WEST_WHEEL,MID_WHEEL,EAST_WHEEL]

var drained := false
var north_down := true
var memorial_requested := false

func _init() -> void:
	player = ENTRY
	foe_state = Sentry.DEAD
	foe_hp = 0
	status = "One counterweight lowers one gangway. Each landing has a wheel."

func configure(level: String) -> void:
	drained = level == Sluice.DRAINED
	if drained:
		status = "The upstream drain exposed the bell-ringers' stone walk."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	if (t == "A" and not north_down) or (t == "B" and north_down) or (t in ["L","I"] and not drained):
		return "#"
	return t

func at_wheel() -> bool:
	for wheel: Vector2 in WHEELS:
		if player.distance_to(wheel) < 25.0:
			return true
	return false

func hint() -> String:
	if player.distance_to(ENTRY) < 27.0:
		return "E / B: Back to the spillway keeper"
	if player.distance_to(OUTLET) < 29.0:
		return "E / B: Enter the memorial"
	if drained and player.distance_to(INSCRIPTION) < 26.0:
		return "E / B: Read the bell-ringers' stone"
	if at_wheel():
		return "E / B: Lower the south gangway" if north_down else "E / B: Lower the north gangway"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned: return
	if player.distance_to(ENTRY) < 27.0:
		returned = true
	elif player.distance_to(OUTLET) < 29.0:
		memorial_requested = true
	elif drained and player.distance_to(INSCRIPTION) < 26.0:
		status = "ONE BELL: go up. TWO BELLS: bring a neighbour."
	elif at_wheel():
		north_down = not north_down
		status = "The north gangway comes down. South is raised." if north_down else "The south gangway comes down. North is raised."
