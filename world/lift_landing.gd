extends "res://world/fallen_route.gd"
## A quiet walkable service landing; the platform is the only crossing.
const MAP := [
	"####################",
	"#.........~.....E..#",
	"#...L.....~...##...#",
	"#..###....~........#",
	"#.........D.....C..#",
	"#...G.....~........#",
	"#.....##..~...##...#",
	"#...L.....~.....A..#",
	"#.E.......~...B....#",
	"####################",
]
const ENTRY := Vector2(80,272)
const NORTH := Vector2(144,80)
const SOUTH := Vector2(144,240)
const DECK := Vector2(336,144)
const COURT_DOOR := Vector2(528,48)
const CREW_DOOR := Vector2(528,240)
const LOG := Vector2(528,144)
const BRAKE_DOOR := Vector2(464,272)
const LOG_QUOTE := "Third bell. The crown sealed the lift with the night crew still below."

var north := 0
var south := 0
var locked_in := false
var court_requested := false
var crew_requested := false
var brake_requested := false

func _init() -> void:
	player = ENTRY
	foe_state = Sentry.DEAD
	foe_hp = 0
	status = "Lift plate: three notches total. North takes one more than south."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var mark: String = MAP[c.y][c.x]
	return "#" if mark == "~" else mark

func align_deck() -> void:
	north = 2
	south = 1
	shortcut_open = true
	locked_in = true

func restore_log() -> void:
	align_deck()
	claimed = true
	status = LOG_QUOTE

func hint() -> String:
	if player.distance_to(ENTRY) < 34.0:
		return "E / B: Back to the gallery"
	if player.distance_to(NORTH) < 35.0:
		return "North secured" if locked_in else "E / B: Turn north ratchet"
	if player.distance_to(SOUTH) < 35.0:
		return "South secured" if locked_in else "E / B: Turn south ratchet"
	if player.distance_to(COURT_DOOR) < 34.0:
		return "E / B: Enter the gate court"
	if player.distance_to(CREW_DOOR) < 34.0:
		return "E / B: Use the crew stair" if claimed else "Unmarked stair: route unclear"
	if player.distance_to(BRAKE_DOOR) < 32.0:
		return "E / B: Enter the brakehouse" if claimed else "Brakehouse: read the shift log"
	if player.distance_to(LOG) < 34.0:
		return "E / B: Read the shift log"
	return "North %s  /  South %s" % [north,south]

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 34.0:
		returned = true
		return
	if player.distance_to(COURT_DOOR) < 34.0 and shortcut_open:
		court_requested = true
		return
	if player.distance_to(CREW_DOOR) < 34.0 and shortcut_open:
		if claimed:
			court_requested = true
			crew_requested = true
		else:
			status = "The stair marker is worn away. Find a record of the crew route."
		return
	if player.distance_to(BRAKE_DOOR) < 32.0 and claimed:
		brake_requested = true
		return
	if player.distance_to(LOG) < 34.0 and shortcut_open:
		claimed = true
		status = LOG_QUOTE
		return
	var at_north := player.distance_to(NORTH) < 35.0
	var at_south := player.distance_to(SOUTH) < 35.0
	if not at_north and not at_south:
		return
	if locked_in:
		status = "The platform is braked in place."
		return
	if at_north:
		north = (north+1)%3
	else:
		south = (south+1)%3
	if north+south == 3 and north-south == 1:
		shortcut_open = true
		locked_in = true
		status = "The deck settles into its brake. Cross to the shift keeper's desk."
	else:
		status = "Lift plate: total three; north one more. Current: N%s / S%s." % [north,south]
