extends "res://world/fallen_route.gd"
## The long service loop gets you to the counterweight. The straight rail
## is the only route marked for carrying hot work. The jig can be reheated.
const MAP := [
	"####################",
	"#...#...#....#.....#",
	"#..H....D......W...#",
	"#...#...#.......#..#",
	"#.......#..........#",
	"#..##...#....L.....#",
	"#.......#..........#",
	"#.E................#",
	"#....#......###....#",
	"####################",
]
const ENTRY := Vector2(80,240)
const CRADLE := Vector2(112,80)
const SHUTTER := Vector2(272,80)
const COUNTERWEIGHT := Vector2(432,176)
const TROUGH := Vector2(496,80)
const HEAT_TICKS := 245
var heat_ticks := 0

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "The jig cools quickly. Open the straight rail from the far side first."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func step(heading: Vector2, action := "", guard := false) -> void:
	if heat_ticks > 0:
		heat_ticks -= 1
		if heat_ticks == 0:
			status = "The jig went cold. Reheat it at the cradle and try the straight rail."
	# The tongs occupy both hands. Put the jig down at the trough rather
	# than using a roll to shave off the carry time.
	var carrying := heat_ticks > 0
	super.step(heading,"" if carrying and action != "interact" else action,guard and not carrying)

func restore_pattern() -> void:
	claimed = true
	shortcut_open = true
	status = "The apprentice's pattern is recovered. The straight rail is open."

func hint() -> String:
	if player.distance_to(ENTRY) < 29.0:
		return "E / B: Back to Patternworks"
	if player.distance_to(CRADLE) < 28.0 and not claimed:
		return "E / B: Heat and lift the jig"
	if player.distance_to(COUNTERWEIGHT) < 29.0 and not shortcut_open:
		return "E / B: Raise the straight rail"
	if player.distance_to(TROUGH) < 29.0 and not claimed:
		return "E / B: Quench the hot jig"
	return ""

func interact() -> void:
	if player.distance_to(ENTRY) < 29.0:
		returned = true
	elif player.distance_to(CRADLE) < 28.0 and not claimed:
		if fighter.phase != Fighter.Phase.IDLE:
			status = "Finish the move before picking up the tongs."
			return
		heat_ticks = HEAT_TICKS
		status = "Jig hot. Carry it along the straight rail. Both hands are occupied."
	elif player.distance_to(COUNTERWEIGHT) < 29.0 and not shortcut_open:
		shortcut_open = true
		status = "The rail is clear. The cradle and trough now share a straight run."
	elif player.distance_to(TROUGH) < 29.0 and not claimed:
		if heat_ticks == 0 or not shortcut_open:
			status = "The bath needs a hot jig. Open the rail and bring it straight across."
			return
		heat_ticks = 0
		restore_pattern()
		status = "Close Quench recovered. Try the new bench back in Patternworks."
