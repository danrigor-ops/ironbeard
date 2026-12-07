extends "res://world/fallen_route.gd"
## Crate occupies a solid grid cell; reset winch is available from the entry side.
const MAP := [
	"####################",
	"#..............C...#",
	"#..###......###....#",
	"#....G...#.........#",
	"#..G.....#...P....D#",
	"#.......##.........#",
	"#...............G..#",
	"#...##.............#",
	"#.E.R......####....#",
	"####################",
]
const ENTRY := Vector2(80,272)
const CRANK := Vector2(144,272)
const DISPATCH := Vector2(496,48)
const OUTLET := Vector2(592,144)
const CRATE_START := Vector2i(10,6)
const WEIGH_CELL := Vector2i(13,4)
const RECEIPT := "The levy says every sack was delivered. These crates never left Blackstone."

var crate := CRATE_START
var crate_slid := 0
var crate_from := CRATE_START
var inspected := false

func _init() -> void:
	player = ENTRY
	foe_state = Sentry.DEAD
	foe_hp = 0
	status = "Empty shelves. The dispatch scale controls the inner passage."

func map_tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func tile(c: Vector2i) -> String:
	return "#" if c == crate else map_tile(c)

func cell_center(c: Vector2i) -> Vector2:
	return Vector2(c*32)+Vector2(16,16)

func crate_display() -> Vector2:
	return cell_center(crate_from).lerp(cell_center(crate),1.0-float(crate_slid)/8.0).round()

func step(heading: Vector2, action := "", guard := false) -> void:
	crate_slid = maxi(0,crate_slid-1)
	super.step(heading,action,guard)

func restore_scale() -> void:
	crate = WEIGH_CELL
	crate_from = WEIGH_CELL
	crate_slid = 0
	shortcut_open = true
	status = "The scale is set. The inner passage stays open."

func _push() -> void:
	if crate_slid > 0 or shortcut_open:
		return
	var toward := cell_center(crate)-player
	var step_cell := Vector2i(signi(roundi(toward.x)),0) if absf(toward.x) >= absf(toward.y) else Vector2i(0,signi(roundi(toward.y)))
	var across := absf(toward.y) if step_cell.x != 0 else absf(toward.x)
	if across > 15.0 or step_cell == Vector2i.ZERO:
		status = "Stand squarely on one side of the crate."
		return
	var next := crate+step_cell
	if map_tile(next) not in [".","P","G"]:
		status = "The crate caught on the wall. Use the return winch if it jams."
		return
	crate_from = crate
	crate = next
	crate_slid = 8
	if crate == WEIGH_CELL:
		shortcut_open = true
		status = "The dispatch latch lifts. The loaded crate holds the scale down."

func hint() -> String:
	if player.distance_to(ENTRY) < 33.0:
		return "E / B: Back to the bastion"
	if player.distance_to(CRANK) < 30.0:
		return "Return winch: locked" if shortcut_open else "E / B: Reset the crate"
	if player.distance_to(DISPATCH) < 33.0:
		return "E / B: Read the dispatch marks"
	if player.distance_to(cell_center(crate)) < 36.0 and not shortcut_open:
		return "E / B: Push the marked crate"
	if player.distance_to(OUTLET) < 37.0:
		return "E / B: Inspect the inner passage" if shortcut_open else "Inner passage: scale is empty"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 33.0:
		returned = true
	elif player.distance_to(CRANK) < 30.0:
		if not shortcut_open:
			crate = CRATE_START
			crate_from = crate
			crate_slid = 0
			status = "The crate rolled back to the start. Push it onto the copper scale."
	elif player.distance_to(DISPATCH) < 33.0:
		inspected = true
		status = RECEIPT
	elif player.distance_to(cell_center(crate)) < 36.0 and not shortcut_open:
		_push()
	elif player.distance_to(OUTLET) < 37.0 and shortcut_open:
		status = "The inner passage is open. The current build ends here."
