extends "res://world/fallen_route.gd"
## Pre-dwarven infrastructure conducts a shared current without binding it to a single post.
const MAP := [
	"####################",
	"#........##.......X#",
	"#....N...##...#....#",
	"#........##....W...#",
	"#..###...##....##..#",
	"#.E.......D........#",
	"#....#...##....#A..#",
	"#....S...##........#",
	"#........##........#",
	"####################",
]
const ENTRY := Vector2(80,176)
const NORTH := Vector2(176,80)
const SOUTH := Vector2(176,240)
const RECEIVER := Vector2(304,176)
const BRIDGE := Vector2(336,176)
const ARCHIVE_STAIR := Vector2(528,208)
const WITNESS := Vector2(496,112)
const OUTLET := Vector2(592,48)
const BURIED_NORTH := Vector2(272,80)
const BURIED_SOUTH := Vector2(272,240)
const SERVICE := Vector2(240,176)

enum Dial { DEAD_END, OPEN_CIRCUIT, SHARE }

var north := Dial.DEAD_END
var south := Dial.OPEN_CIRCUIT
var witness_read := false
var workshop_requested := false
var archive_requested := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "Two posts, one seam. No royal seal anywhere."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	return ("." if shortcut_open else "#") if t == "X" else t

func terminal(at_north: bool) -> Vector2:
	var dial := north if at_north else south
	match dial:
		Dial.SHARE:
			return RECEIVER
		Dial.DEAD_END:
			return BURIED_NORTH if at_north else BURIED_SOUTH
	return SERVICE

func restore_seam() -> void:
	north = Dial.SHARE
	south = Dial.SHARE
	shortcut_open = true
	status = "Both posts feed the same seam. The crossing holds."

func hint() -> String:
	if player.distance_to(ENTRY) < 29.0:
		return "E / B: Back to the command hall"
	if player.distance_to(NORTH) < 30.0 or player.distance_to(SOUTH) < 30.0:
		return "Receiver connected" if shortcut_open else "E / B: Turn the relay"
	if player.distance_to(WITNESS) < 28.0:
		return "E / B: Read the stone rubbing"
	if shortcut_open and player.distance_to(ARCHIVE_STAIR) < 28.0:
		return "E / B: Enter the names archive"
	if player.distance_to(OUTLET) < 33.0:
		return "E / B: Enter the lower workshop" if shortcut_open else "The workshop is across the seam"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 29.0:
		returned = true
		return
	if player.distance_to(WITNESS) < 28.0 and shortcut_open:
		witness_read = true
		status = "A foreman's rule: No voice shall hold the stone alone."
		return
	if shortcut_open:
		if player.distance_to(ARCHIVE_STAIR) < 28.0:
			archive_requested = true
		elif player.distance_to(OUTLET) < 33.0:
			workshop_requested = true
		return
	var at_north := player.distance_to(NORTH) < 30.0
	if not at_north and player.distance_to(SOUTH) >= 30.0:
		return
	if at_north:
		north = (north+1)%3
	else:
		south = (south+1)%3
	if north == Dial.SHARE and south == Dial.SHARE:
		restore_seam()
	else:
		var active := north if at_north else south
		if active == Dial.SHARE:
			status = "One post feeds the seam. It needs the other before it holds."
		elif active == Dial.DEAD_END:
			status = "The rail ends under solid stone. Turn the relay again."
		else:
			status = "The rail vents into the service pit. Trace it to the seam."
